{
  lib,
  pkgs,
  systemd,
  tokenFile,
}: files: let
  encode = s: lib.concatMapStringsSep "/" lib.strings.escapeURL (lib.splitString "/" s);
in
  pkgs.writeShellApplication {
    name = "llama-models-fetch";
    runtimeInputs = [pkgs.python3Packages.huggingface-hub pkgs.aria2 pkgs.curl pkgs.coreutils systemd];
    text = ''
      set -m
      hub=https://huggingface.co
      hub_host=''${hub#*://}
      hub_host=''${hub_host%%:*}
      interval=30
      # A tool that moved fewer bytes than stall_floor over stall_window is dead. The same size
      # is the least a partial file must hold to be kept, and the least a run must move to not
      # count as failed.
      stall_floor=1048576
      stall_window=180
      fail_limit=3
      url_ok='^[A-Za-z0-9._~:/?#@!$&()*+,;=%-]+$'
      ok=0 failed=0 skipped=0
      size=0 target="" lk="" retry="" reason="" trail="" http=0 stalled="" limited="" hf_ok=1 cooldown=0 run_moved=0 kept=""
      hf_bin=$(command -v hf)

      # The cache directory holds the tool logs, which can hold signed urls.
      chmod 700 "$CACHE_DIRECTORY"

      human() {
        numfmt --to=iec-i --suffix=B "$1"
      }

      sized() {
        if [ "$size" -gt 0 ]; then human "$size"; else echo "size unknown"; fi
      }

      record() {
        echo "$2" > "$1.state"
      }

      put() {
        echo "$2" > "$1.new" && mv -T "$1.new" "$1"
      }

      work_of() {
        echo "$(dirname "$1")/.fetch-$(basename "$1")"
      }

      drop_work() {
        rm -rf "$(work_of "$1")"
        rm -f "$1.part" "$1.part.aria2" "$1.curl" "$1.progress" "$1.last" "$1.fails"
      }

      # Takes the downloader of an interrupted file from what is on disk when no record was
      # written, and keeps the last progress for status.
      reset() {
        rm -f "$1.state"
        if [ -f "$1.progress" ]; then mv -f "$1.progress" "$1.last"; fi
        if [ ! -e "$1.job" ]; then
          if [ -e "$1.part.aria2" ]; then
            put "$1.job" aria2 || :
          elif [ -e "$1.curl" ]; then
            put "$1.job" curl || :
          elif [ -d "$(work_of "$1")" ]; then
            put "$1.job" hf || :
          fi
        fi
      }

      # Sets kept to the tool that holds a partial file of at least stall_floor bytes, aria2 or
      # curl, and to nothing if there is none. Less than that is not worth keeping.
      find_partial() {
        local bytes
        kept=""
        if [ -e "$1.part.aria2" ]; then
          bytes=$(stat -c %s "$1.part" 2> /dev/null || echo 0)
          kept=aria2
        else
          bytes=$(stat -c %s "$1.curl" 2> /dev/null || echo 0)
          kept=curl
        fi
        if [ "$bytes" -lt "$stall_floor" ]; then kept=""; fi
      }

      ingress() {
        local value
        value=$(systemctl show llama-models-fetch.service --property=IPIngressBytes --value 2>/dev/null) || value=
        case "$value" in
          "" | *[!0-9]*) echo -1 ;;
          *) if [ "''${#value}" -gt 18 ]; then echo -1; else echo "$value"; fi ;;
        esac
      }

      # One request, no redirect followed, https only. The bearer goes only to the Hub
      # origin, and the url goes in on stdin, because a redirect of the Hub can be signed.
      request() {
        local scheme=''${hub%%:*}
        {
          if [ -n "$2" ] && [[ "$1" == "$hub"/* ]]; then printf 'header = "Authorization: Bearer %s"\n' "$2"; fi
          printf 'url = "%s"\n' "$1"
        } | curl --disable --config - --silent --head --max-time 30 --proto "=$scheme" --proto-redir "=$scheme" --max-redirs 0 \
          --output /dev/null --write-out '%{http_code}|%header{x-linked-size}|%header{content-length}|%header{retry-after}|%header{link}|%header{x-xet-refresh-route}|%{redirect_url}'
      }

      # Asks the Hub about a file and sets lk: ok (target is a signed url on another host),
      # direct (the Hub serves it itself), refused, gone, limit, bad or transient. It also
      # sets hf_ok to 0 when the answer would make hf send the token anywhere but the exact
      # Hub origin: hf forwards it to its own list of Hub hosts (hf.co) on a redirect, to a
      # host of the same name on another port or scheme, and to the xet route the Hub names.
      # aria2 sends every header to the targets of redirects too (src/HttpRequest.cc,
      # createRequest), so the downloaders that take a url never get the token.
      lookup() {
        local current=$hub$1 out code linked length link route next rest host _
        size=0 target="" lk=transient retry="" hf_ok=1
        for _ in 1 2 3 4; do
          out=$(request "$current" "$2") || out=
          IFS='|' read -r code linked length retry link route next <<< "$out"
          if [ "$size" -eq 0 ] && [ -n "$linked" ]; then size=$linked; fi
          if [ "$size" -eq 0 ] && [ "$code" = 200 ] && [ -n "$length" ]; then size=$length; fi
          if [ -n "$route" ] && [[ "$route" != "$hub"/* ]]; then hf_ok=0; fi
          rest=$link
          while [[ "$rest" =~ \<([^\>]*)\>\;[[:space:]]*rel=\"xet-auth\" ]]; do
            if [[ "''${BASH_REMATCH[1]}" != "$hub"/* ]]; then hf_ok=0; fi
            rest=''${rest#*"''${BASH_REMATCH[0]}"}
          done
          case "$code" in
            301 | 302 | 303 | 307 | 308)
              if [[ ! "$next" =~ $url_ok ]] || [[ "$next" != "''${hub%%:*}"://* ]]; then
                lk=bad hf_ok=0
                return
              fi
              if [[ "$next" == "$hub"/* ]]; then
                current=$next
                continue
              fi
              host=''${next#*://}
              host=''${host%%/*}
              case "$host" in *@* | "$hub_host"* | hf.co* | hub-ci.huggingface.co*) hf_ok=0 ;; esac
              target=$next lk=ok
              return
              ;;
            200) lk=direct target=$current ;;
            401 | 403) lk=refused ;;
            404) lk=gone ;;
            429) lk=limit ;;
            *) hf_ok=0 ;;
          esac
          return
        done
        lk=bad hf_ok=0
      }

      # A rate limit holds for the whole Hub, so the deadline is kept in memory first and then
      # on disk for later runs.
      rate_limit() {
        local wait=300 now at
        now=$(date +%s)
        if [[ "$retry" =~ ^[0-9]{1,6}$ ]]; then
          wait=$((10#$retry))
        elif [ -n "$retry" ] && at=$(date -d "$retry" +%s 2> /dev/null); then
          wait=$((at - now))
        fi
        if [ "$wait" -lt 1 ] || [ "$wait" -gt 86400 ]; then wait=300; fi
        cooldown=$((now + wait))
        put "$CACHE_DIRECTORY/not-before" "$cooldown" || echo "could not record the rate limit deadline, sending no more requests in this run" >&2
      }

      held() {
        local deadline now
        deadline=$(cat "$CACHE_DIRECTORY/not-before" 2> /dev/null || echo 0)
        case "$deadline" in "" | *[!0-9]*) deadline=0 ;; esac
        if [ "$cooldown" -gt "$deadline" ]; then deadline=$cooldown; fi
        now=$(date +%s)
        if [ "$deadline" -gt "$now" ]; then
          limited="rate limited, retry after $((deadline - now)) s"
          return 0
        fi
        return 1
      }

      no_hf() {
        if [ -n "$token" ] && [ "$hf_ok" = 0 ]; then
          echo "hf is not used for $label: the Hub named a host other than $hub for the token" >&2
        else
          return 1
        fi
      }

      verdict() {
        local dest=$1 gated=$2 repo=$3 label=$4
        case "$lk" in
          refused)
            if [ "$gated" = 1 ]; then
              echo "skipped $label: the Hub refused access, the token is invalid or the account has not accepted the terms of $repo" >&2
              record "$dest" "skipped: access refused, accept the terms of $repo or check the token"
              return 2
            fi
            echo "failed $label: HTTP 401 or 403" >&2
            record "$dest" "failed: HTTP 401 or 403"
            return 1
            ;;
          gone)
            echo "failed $label: HTTP 404" >&2
            record "$dest" "failed: HTTP 404, not found"
            return 1
            ;;
          limit)
            rate_limit
            held || :
            echo "failed $label: $limited" >&2
            record "$dest" "failed: $limited"
            return 1
            ;;
        esac
      }

      # Percent and speed of a downloader. aria2 reports its own figure, the others are
      # measured: hf by the bytes written (hf-xet writes in order while pieces arrive out of
      # order, so it moves in steps), curl by the size of its file.
      measure() {
        local dest=$1 tool=$2 part total=0
        case "$tool" in
          aria2) cat "$CACHE_DIRECTORY/aria2.completed" 2> /dev/null || echo 0 ;;
          curl) stat -c %s "$dest.curl" 2> /dev/null || echo 0 ;;
          hf)
            for part in "$(work_of "$dest")"/.cache/huggingface/download/*.incomplete; do
              if [ -f "$part" ]; then total=$((total + $(stat -c %s "$part" 2> /dev/null || echo 0))); fi
            done
            echo "$total"
            ;;
        esac
      }

      # hf retries a 429 by itself, waiting as long as the Hub says, and logs each one with
      # its wait. This reads that log, so the cooldown starts at the first 429 and not after
      # the last retry.
      hf_limit() {
        local text
        text=$(cat "$CACHE_DIRECTORY/hf.err" 2> /dev/null) || return 1
        [[ "$text" =~ HTTP\ Error\ 429 ]] || return 1
        retry=""
        if [[ "$text" =~ Waiting\ ([0-9]+) ]]; then retry=''${BASH_REMATCH[1]}; fi
      }

      # The one stall rule, for all three downloaders: a tool is dead, and dropped, when its
      # own figure moved less than stall_floor bytes over the last stall_window. A download
      # that is slow but moves is never dropped. hf writes in steps, so for hf the unit must
      # also have received less than that. Where the window has no usable byte counter
      # (missing or reset samples), only the bytes written count.
      supervise() {
        local pid=$1 dest=$2 label=$3 tool=$4 shown=$SECONDS now done_bytes net speed=0 prev=-1 prev_net=-1 net_bad=-1 head=0 n=0 span moved line first_seen=-1 last_seen=0
        local -a at have got
        stalled=""
        while kill -0 "$pid" 2> /dev/null; do
          sleep 2
          now=$SECONDS
          done_bytes=$(measure "$dest" "$tool")
          if [ "$first_seen" -lt 0 ] && [ "$done_bytes" -gt 0 ]; then first_seen=$done_bytes; fi
          last_seen=$done_bytes
          net=-1
          if [ "$tool" = hf ]; then
            net=$(ingress)
            if [ "$net" -lt 0 ] || [ "$net" -lt "$prev_net" ]; then net_bad=$n; fi
            if [ "$net" -ge 0 ]; then prev_net=$net; fi
          fi
          if [ "$prev" -ge 0 ] && [ "$tool" != hf ]; then speed=$(((done_bytes - prev) / 2)); fi
          prev=$done_bytes
          if [ "$size" -gt 0 ]; then
            echo "$done_bytes $size $speed $tool" > "$dest.progress.new" && mv -T "$dest.progress.new" "$dest.progress"
          fi
          at[n]=$now have[n]=$done_bytes got[n]=$net
          n=$((n + 1))
          if [ $((now - shown)) -ge "$interval" ]; then
            line="$label:"
            if [ "$size" -gt 0 ]; then line+=" $((done_bytes * 100 / size))%"; fi
            if [ "$tool" = hf ]; then line+=" written"; fi
            line+=" $(human "$done_bytes")"
            if [ "$size" -gt 0 ]; then line+=" of $(human "$size")"; fi
            if [ "$tool" != hf ]; then line+=" at $(human "$speed")/s"; fi
            echo "$line"
            shown=$now
          fi
          while [ $((head + 1)) -lt "$n" ] && [ $((now - at[head + 1])) -ge "$stall_window" ]; do head=$((head + 1)); done
          span=$((now - at[head]))
          if [ "$span" -ge "$stall_window" ]; then
            moved=$((done_bytes - have[head]))
            if [ "$moved" -lt "$stall_floor" ]; then
              if [ "$tool" != hf ]; then
                stalled="stalled ($((moved / 1024)) KiB in $((stall_window / 60)) min)"
              elif [ "$net_bad" -ge "$head" ]; then
                stalled="stalled (no bytes written over $((stall_window / 60)) min, no usable byte counter)"
              elif [ $((net - got[head])) -lt "$stall_floor" ]; then
                stalled="stalled ($(((net - got[head]) / 1024)) KiB received, $((moved / 1024)) KiB written over $((stall_window / 60)) min)"
              fi
            fi
          fi
          if [ "$tool" = hf ] && hf_limit; then stalled="rate limited"; fi
          if [ -n "$stalled" ]; then
            kill -TERM -- "-$pid" 2> /dev/null || :
            for _ in 1 2 3 4 5 6 7 8 9 10; do
              if ! kill -0 "$pid" 2> /dev/null; then break; fi
              sleep 1
            done
            kill -KILL -- "-$pid" 2> /dev/null || :
            break
          fi
        done
        if [ "$last_seen" -gt "$first_seen" ] && [ "$first_seen" -ge 0 ]; then run_moved=$((run_moved + last_seen - first_seen)); fi
      }

      # The three downloaders run as background jobs, so the stall rule can stop each with
      # its whole process group. hf gets an environment of its own: no inherited HF_*
      # setting, only the Hub, and the token when there is one.
      start_hf() {
        local dest=$1 token=$2 stage
        stage=$(work_of "$dest")
        rm -rf "$stage"
        mkdir -p "$stage"
        (umask 077 && : > "$CACHE_DIRECTORY/hf.err")
        exec env -i PATH=${pkgs.coreutils}/bin HOME="$CACHE_DIRECTORY" HF_HOME="$CACHE_DIRECTORY" HF_ENDPOINT="$hub" \
          HF_HUB_DISABLE_TELEMETRY=1 HF_HUB_DISABLE_PROGRESS_BARS=1 HF_HUB_DISABLE_UPDATE_CHECK=1 \
          SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt ''${token:+HF_TOKEN_PATH=${lib.escapeShellArg tokenFile}} \
          "$hf_bin" download "$repo" "$file" --revision "$rev" --local-dir "$stage" > /dev/null 2> "$CACHE_DIRECTORY/hf.err"
      }

      # aria2 continues from the control file next to the partial file. Eight connections:
      # Hugging Face documents no limit per file, so this is a guess that is gentler than
      # the 16 that worked in a test.
      start_aria2() {
        local dest=$1 line
        rm -f "$CACHE_DIRECTORY/aria2.log" "$CACHE_DIRECTORY/aria2.completed"
        (umask 077 && : > "$CACHE_DIRECTORY/aria2.log")
        printf '%s\n out=%s\n' "$target" "$(basename "$dest").part" |
          aria2c --no-conf --input-file=- --dir="$(dirname "$dest")" \
            --split=8 --max-connection-per-server=8 --min-split-size=1M \
            --file-allocation=none --continue=true --auto-file-renaming=false --allow-overwrite=true \
            --auto-save-interval=5 --connect-timeout=30 --timeout=60 --max-tries=1 \
            --summary-interval=1 --human-readable=false --download-result=hide --console-log-level=error \
            --follow-torrent=false --follow-metalink=false \
            --log="$CACHE_DIRECTORY/aria2.log" --log-level=error \
            --ca-certificate=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt 2> /dev/null |
          while IFS= read -r line; do
            if [[ "$line" =~ ^\[#[0-9a-f]+\ ([0-9]+)B/ ]]; then echo "''${BASH_REMATCH[1]}" > "$CACHE_DIRECTORY/aria2.completed"; fi
          done
      }

      # curl continues a partial of its own with --continue-at. It never continues an aria2
      # partial: aria2 writes its segments out of order, so that file has holes.
      start_curl() {
        local dest=$1 scheme=''${hub%%:*}
        printf 'url = "%s"\n' "$target" |
          curl --disable --config - --silent --fail --location --max-redirs 5 --proto "=$scheme" --proto-redir "=$scheme" \
            --continue-at - --connect-timeout 30 --output "$dest.curl" \
            --write-out '%{http_code}|%header{retry-after}' > "$CACHE_DIRECTORY/curl.out"
      }

      aria_reason() {
        case "$1" in
          2) echo "timeout" ;;
          3) echo "not found" ;;
          6) echo "network problem" ;;
          8) echo "server cannot resume" ;;
          9) echo "no space left" ;;
          19) echo "name resolution failed" ;;
          22) echo "HTTP error" ;;
          24) echo "authorization failed" ;;
          *) echo "exit $1" ;;
        esac
      }

      # Leaves "$dest.part" and returns 0, or returns 1 with a short reason from a fixed set
      # in $reason and the HTTP status of the download request, if known, in $http.
      download_with() {
        local tool=$1 dest=$2 label=$3 token=$4 pid rc=0 stage
        http=0 reason="" retry=""
        rm -f "$CACHE_DIRECTORY/curl.out"
        "start_$tool" "$dest" "$token" &
        pid=$!
        supervise "$pid" "$dest" "$label" "$tool"
        wait "$pid" || rc=$?
        rm -f "$dest.progress"
        case "$tool" in
          aria2)
            if [[ "$(cat "$CACHE_DIRECTORY/aria2.log" 2> /dev/null)" =~ response\ status\ is\ not\ successful\.\ status=([0-9]+) ]]; then http=''${BASH_REMATCH[1]}; fi
            ;;
          curl)
            if [ -f "$CACHE_DIRECTORY/curl.out" ]; then IFS='|' read -r http retry < "$CACHE_DIRECTORY/curl.out" || :; fi
            http=$((10#''${http:-0}))
            if [ "$rc" -eq 0 ]; then mv -T "$dest.curl" "$dest.part" || rc=1; fi
            ;;
          hf)
            stage=$(work_of "$dest")
            if [ "$rc" -eq 0 ]; then mv -T "$stage/$file" "$dest.part" || rc=1; fi
            rm -rf "$stage"
            ;;
        esac
        if [ "$tool" = hf ] && [ "$rc" -ne 0 ] && hf_limit; then
          http=429
          reason="failed (HTTP 429)"
          return 1
        fi
        if [ -n "$stalled" ]; then
          reason=$stalled
          return 1
        fi
        if [ "$rc" -eq 0 ]; then return 0; fi
        if [ "$http" -gt 0 ]; then
          reason="failed (HTTP $http)"
        elif [ "$tool" = aria2 ]; then
          reason="failed ($(aria_reason "$rc"))"
        else
          reason="failed (exit $rc)"
        fi
        return 1
      }

      fetch() {
        local path=$1 repo=$2 rev=$3 file=$4 dest=$5 want=$6 gated=$7 label=$2/$4
        local token="" got tool how=fresh again=0 rc v ran=0 fails
        if [ -f "$dest" ] && [ "$(cat "$dest.ok" 2> /dev/null)" = "$want" ]; then return 0; fi
        mkdir -p "$(dirname "$dest")" || return 1
        if [ -d "$dest" ]; then
          echo "failed $label: the destination is a directory" >&2
          record "$dest" "failed: the destination is a directory"
          return 1
        fi
        # A marker of another pin must be gone before anything moves onto the destination.
        if ! rm -f "$dest.ok"; then
          echo "failed $label: could not remove the old marker" >&2
          record "$dest" "failed: could not remove $dest.ok"
          return 1
        fi
        if [ -f "$dest" ]; then
          echo "verifying $label"
          got=$(sha256sum "$dest" | cut -d' ' -f1)
          if [ "$got" = "$want" ]; then
            settle "$dest" "$want" "$label"
            return $?
          fi
          echo "sha256 of $label is $got, want $want" >&2
          rm -f "$dest"
        fi
        if [ -f "$dest.part" ] && [ ! -e "$dest.part.aria2" ]; then
          echo "verifying $label"
          got=$(sha256sum "$dest.part" | cut -d' ' -f1)
          if [ "$got" = "$want" ]; then
            place "$dest" "$want" "$label"
            return $?
          fi
          rm -f "$dest.part"
        fi
        read -r token 2> /dev/null < ${lib.escapeShellArg tokenFile} || :
        if [ "$gated" = 1 ] && [ -z "$token" ]; then
          echo "skipped $label: gated without token in ${tokenFile}" >&2
          record "$dest" "skipped: no token"
          return 2
        fi
        if held; then
          record "$dest" "failed: $limited"
          return 1
        fi
        rm -f "$dest.state"
        lookup "$path" "$token"
        rc=0
        verdict "$dest" "$gated" "$repo" "$label" || rc=$?
        if [ "$rc" -ne 0 ]; then return "$rc"; fi

        # The one place that picks the downloader. A partial file that holds data is only
        # continued by the tool that wrote it, aria2 or curl. After fail_limit failed runs in
        # a row it is dropped, and the file starts clean with the next tool. hf cannot resume,
        # so a record of hf in $dest.job means it was cut off and aria2 starts the file clean.
        find_partial "$dest"
        fails=$(cat "$dest.fails" 2> /dev/null || echo 0)
        case "$fails" in "" | *[!0-9]*) fails=0 ;; esac
        run_moved=0
        tool=aria2
        if [ -n "$kept" ] && [ "$fails" -ge "$fail_limit" ]; then
          echo "dropping the $kept partial file of $label after $fails failed runs in a row" >&2
          fails=0
          if [ "$kept" = aria2 ]; then tool=hf; fi
          drop_work "$dest"
          kept=""
        elif [ -n "$kept" ]; then
          tool=$kept how=resume
        elif [ "$(cat "$dest.job" 2> /dev/null)" = hf ]; then
          how=afterhf
        fi
        if [ "$tool" = hf ] && no_hf; then tool=curl; fi
        trail=""
        while [ -n "$tool" ]; do
          put "$dest.job" "$tool" || return 1
          if [ "$how" != resume ] && [ "$again" = 0 ]; then drop_work "$dest"; fi
          ran=0
          if [ "$tool" != hf ] && [ "$lk" != ok ] && ! { [ "$lk" = direct ] && [ "$gated" = 0 ]; }; then
            reason="failed (no signed url, the lookup said $lk)"
            http=0
            rc=1
          else
            if [ "$how" = resume ]; then
              echo "resuming $label with $tool"
            elif [ "$how" = afterhf ]; then
              echo "downloading $label with $tool, an earlier hf attempt did not finish ($(sized))"
            else
              echo "downloading $label with $tool ($(sized))"
            fi
            rc=0
            ran=1
            download_with "$tool" "$dest" "$label" "$token" || rc=$?
          fi
          if [ "$rc" -eq 0 ]; then break; fi
          trail+="$tool $reason; "
          if [ "$http" = 429 ]; then
            rate_limit
            held || :
            echo "failed $label: $limited" >&2
            record "$dest" "failed: $limited"
            return 1
          fi
          # The next downloader is recorded before the lookup, so a kill during the lookup
          # keeps the choice. The Hub decides what the failure was, not the text of a tool:
          # a refusal or a rate limit ends the file, anything else goes on with a fresh
          # signed url.
          case "$tool" in
            aria2) v=hf ;;
            hf) v=curl ;;
            *) v="" ;;
          esac
          # A partial file that holds data is never left to another tool.
          find_partial "$dest"
          if [ -n "$kept" ]; then v=""; fi
          if [ -n "$v" ]; then put "$dest.job" "$v" || return 1; fi
          lookup "$path" "$token"
          rc=0
          verdict "$dest" "$gated" "$repo" "$label" || rc=$?
          if [ "$rc" -eq 1 ]; then put "$dest.job" "$tool" || :; fi
          if [ "$rc" -ne 0 ]; then return "$rc"; fi
          # A signed url that expired is replaced once, and the partial file is kept.
          if [ "$again" = 0 ] && [ "$tool" != hf ] && [ "$lk" = ok ] && { [ "$http" = 401 ] || [ "$http" = 403 ]; }; then
            again=1
            how=resume
            echo "$tool was refused by the signed url, trying a new one" >&2
            continue
          fi
          again=0
          # hf gets the token only when the Hub named no host but its own origin for it.
          if [ "$v" = hf ] && no_hf; then v=curl; fi
          if [ -n "$v" ]; then echo "$tool $reason, falling back to $v" >&2; fi
          tool=$v how=fresh
        done
        if [ -n "$tool" ]; then
          publish "$dest" "$want" "$label"
          return $?
        fi
        echo "failed $label: ''${trail%; }" >&2
        record "$dest" "failed: ''${trail%; }"
        if [ ! -e "$dest.part.aria2" ] && [ ! -e "$dest.curl" ]; then rm -f "$dest.job"; fi
        find_partial "$dest"
        if [ -z "$kept" ]; then
          rm -f "$dest.fails"
        elif [ "$ran" = 1 ] && { [ "$lk" = ok ] || [ "$lk" = direct ]; }; then
          if [ "$run_moved" -lt "$stall_floor" ]; then put "$dest.fails" $((fails + 1)) || :; else rm -f "$dest.fails"; fi
        fi
        return 1
      }

      # Every step is checked in these three, because a function called with || has no errexit.
      settle() {
        if ! put "$1.ok" "$2"; then
          echo "failed $3: could not write the marker next to the file" >&2
          record "$1" "failed: could not write $1.ok"
          return 1
        fi
        rm -f "$1.state" "$1.job"
        drop_work "$1"
        echo "verified $3"
      }

      place() {
        if ! mv -T "$1.part" "$1"; then
          echo "failed $3: could not move the file to its destination" >&2
          record "$1" "failed: could not move the file to its destination"
          return 1
        fi
        settle "$1" "$2" "$3"
      }

      publish() {
        local dest=$1 want=$2 label=$3 got
        record "$dest" "verifying" || return 1
        got=$(sha256sum "$dest.part" | cut -d' ' -f1)
        if [ "$got" != "$want" ]; then
          echo "hash mismatch $label: got $got, want $want" >&2
          drop_work "$dest"
          rm -f "$dest.job"
          record "$dest" "hash mismatch"
          return 1
        fi
        place "$dest" "$want" "$label"
      }

      tally() {
        local rc=0
        "$@" || rc=$?
        case "$rc" in
          0) ok=$((ok + 1)) ;;
          2) skipped=$((skipped + 1)) ;;
          *) failed=$((failed + 1)) ;;
        esac
      }

      ${lib.concatMapStrings (m: ''
          reset ${lib.escapeShellArg m.dest}
        '')
        files}

      ${lib.concatMapStrings (m: ''
          tally fetch ${lib.escapeShellArgs ["/${encode m.repo}/resolve/${encode m.rev}/${encode m.file}" m.repo m.rev m.file m.dest m.sha256]} ${
            if m.gated
            then "1"
            else "0"
          }
        '')
        files}

      echo "$ok ok, $failed failed, $skipped skipped"
      [ "$failed" -eq 0 ]
    '';
  }
