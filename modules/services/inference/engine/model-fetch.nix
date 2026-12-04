{
  lib,
  pkgs,
  tokenFile,
}: files:
pkgs.writeShellApplication {
  name = "llama-models-fetch";
  runtimeInputs = [pkgs.curl pkgs.coreutils];
  text = ''
    interval=30
    ok=0 failed=0 skipped=0

    human() {
      numfmt --to=iec-i --suffix=B "$1"
    }

    bearer() {
      if [ -n "$1" ]; then printf 'header = "Authorization: Bearer %s"\n' "$1"; fi
    }

    remote_size() {
      local out code linked length
      out=$(bearer "$2" | curl --config - --silent --head --max-time 30 --output /dev/null --write-out '%{http_code}|%header{x-linked-size}|%header{content-length}' "$1") || out=
      IFS='|' read -r code linked length <<< "$out"
      if [ -n "$linked" ]; then
        echo "$linked"
      elif [ "$code" = 200 ] && [ -n "$length" ]; then
        echo "$length"
      else
        echo 0
      fi
    }

    report() {
      local part=$1 total=$2 label=$3 last now
      last=$(stat -c %s "$part" 2>/dev/null || echo 0)
      while sleep "$interval"; do
        now=$(stat -c %s "$part" 2>/dev/null || echo 0)
        if [ "$total" -gt 0 ]; then
          echo "$label: $((now * 100 / total))% $(human "$now") of $(human "$total") at $(human "$(((now - last) / interval))")/s"
        else
          echo "$label: $(human "$now") at $(human "$(((now - last) / interval))")/s"
        fi
        last=$now
      done
    }

    fetch() {
      local url=$1 dest=$2 want=$3 gated=$4 repo=$5 label=$5/$6 rc=0 got code ticker total token=""
      if [ -f "$dest" ] && [ "$(cat "$dest.ok" 2>/dev/null)" = "$want" ]; then
        return 0
      fi
      mkdir -p "$(dirname "$dest")"
      if [ -f "$dest" ]; then
        echo "verifying $label"
        got=$(sha256sum "$dest" | cut -d' ' -f1)
        if [ "$got" = "$want" ]; then
          echo "$want" > "$dest.ok"
          echo "verified $label"
          return 0
        fi
        echo "sha256 of $label is $got, want $want" >&2
        rm -f "$dest"
      fi
      if [ "$gated" = 1 ]; then
        read -r token 2>/dev/null < ${lib.escapeShellArg tokenFile} || :
        if [ -z "$token" ]; then
          echo "skipped $label: gated without token in ${tokenFile}" >&2
          return 2
        fi
      fi
      total=$(remote_size "$url" "$token")
      if [ "$total" -gt 0 ]; then
        echo "$total" > "$dest.size"
        echo "downloading $label ($(human "$total"))"
      else
        echo "downloading $label (size unknown)"
      fi
      report "$dest.part" "$total" "$label" &
      ticker=$!
      code=$(bearer "$token" | curl --config - --silent --show-error --fail --location --retry 5 --retry-delay 10 --continue-at - --write-out '%{http_code}' --output "$dest.part" "$url") || rc=$?
      kill "$ticker"
      wait "$ticker" || :
      if [ "$gated" = 1 ] && { [ "$code" = 401 ] || [ "$code" = 403 ]; }; then
        echo "skipped $label: HTTP $code, the token is invalid or the account has not accepted the terms of $repo" >&2
        rm -f "$dest.size"
        return 2
      fi
      if [ "$rc" -ne 0 ] && [ "$rc" -ne 33 ]; then
        echo "failed $label (curl exit $rc)" >&2
        return 1
      fi
      got=$(sha256sum "$dest.part" | cut -d' ' -f1)
      if [ "$got" != "$want" ]; then
        echo "hash mismatch $label: got $got, want $want" >&2
        rm -f "$dest.part" "$dest.size"
        return 1
      fi
      mv "$dest.part" "$dest"
      rm -f "$dest.size"
      echo "$want" > "$dest.ok"
      echo "verified $label"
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
        tally fetch ${lib.escapeShellArg "https://huggingface.co/${m.repo}/resolve/${m.rev}/${m.file}"} \
          ${lib.escapeShellArg m.dest} \
          ${m.sha256} ${
          if m.gated
          then "1"
          else "0"
        } ${lib.escapeShellArg m.repo} ${lib.escapeShellArg m.file}
      '')
      files}

    echo "$ok ok, $failed failed, $skipped skipped"
    [ "$failed" -eq 0 ]
  '';
}
