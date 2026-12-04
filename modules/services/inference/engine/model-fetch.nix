{
  lib,
  pkgs,
  tokenFile,
}: files:
pkgs.writeShellApplication {
  name = "llama-models-fetch";
  runtimeInputs = [pkgs.python3Packages.huggingface-hub pkgs.curl pkgs.coreutils];
  text = ''
    interval=30
    ok=0 failed=0 skipped=0 size=0 code=
    endpoint=''${HF_ENDPOINT:-https://huggingface.co}

    export HF_HOME=$CACHE_DIRECTORY
    export HF_HUB_DISABLE_TELEMETRY=1 HF_HUB_DISABLE_PROGRESS_BARS=1 HF_HUB_DISABLE_UPDATE_CHECK=1
    unset HF_TOKEN HF_TOKEN_PATH

    human() {
      numfmt --to=iec-i --suffix=B "$1"
    }

    bearer() {
      if [ -n "$1" ]; then printf 'header = "Authorization: Bearer %s"\n' "$1"; fi
    }

    remote_size() {
      local out linked length
      out=$(bearer "$2" | curl --config - --silent --head --max-time 30 --output /dev/null --write-out '%{http_code}|%header{x-linked-size}|%header{content-length}' "$1") || out=
      IFS='|' read -r code linked length <<< "$out"
      size=0
      if [ -n "$linked" ]; then
        size=$linked
      elif [ "$code" = 200 ] && [ -n "$length" ]; then
        size=$length
      fi
    }

    hf_error() {
      local line
      while IFS= read -r line; do
        case "$line" in
          Error*)
            echo "$line"
            return
            ;;
        esac
      done < "$CACHE_DIRECTORY/hf.err"
      echo "no error message"
    }

    partial_size() {
      local part total=0
      for part in "$1"/.cache/huggingface/download/*.incomplete; do
        if [ -f "$part" ]; then total=$((total + $(stat -c %s "$part" 2>/dev/null || echo 0))); fi
      done
      echo "$total"
    }

    report() {
      local stage=$1 total=$2 label=$3 last now
      last=$(partial_size "$stage")
      while sleep "$interval"; do
        now=$(partial_size "$stage")
        if [ "$total" -gt 0 ]; then
          echo "$label: $((now * 100 / total))% $(human "$now") of $(human "$total") at $(human "$(((now - last) / interval))")/s"
        else
          echo "$label: $(human "$now") at $(human "$(((now - last) / interval))")/s"
        fi
        last=$now
      done
    }

    fetch() {
      local repo=$1 rev=$2 file=$3 dest=$4 want=$5 gated=$6 label=$1/$3 rc=0 got ticker stage token=""
      local -a with_token=()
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
        with_token=(HF_TOKEN_PATH=${lib.escapeShellArg tokenFile})
      fi
      remote_size "$endpoint/$repo/resolve/$rev/$file" "$token"
      if [ "$gated" = 1 ] && { [ "$code" = 401 ] || [ "$code" = 403 ]; }; then
        echo "skipped $label: HTTP $code, the token is invalid or the account has not accepted the terms of $repo" >&2
        return 2
      fi
      stage=$(dirname "$dest")/.fetch-$(basename "$dest")
      rm -rf "$stage"
      mkdir -p "$stage"
      if [ "$size" -gt 0 ]; then
        echo "$size" > "$stage/size"
        echo "downloading $label ($(human "$size"))"
      else
        echo "downloading $label (size unknown)"
      fi
      report "$stage" "$size" "$label" &
      ticker=$!
      env "''${with_token[@]}" hf download "$repo" "$file" --revision "$rev" --local-dir "$stage" > /dev/null 2> "$CACHE_DIRECTORY/hf.err" || rc=$?
      kill "$ticker"
      wait "$ticker" || :
      if [ "$rc" -ne 0 ]; then
        echo "failed $label (hf exit $rc): $(hf_error)" >&2
        rm -rf "$stage"
        return 1
      fi
      got=$(sha256sum "$stage/$file" | cut -d' ' -f1) || got=missing
      if [ "$got" != "$want" ]; then
        echo "hash mismatch $label: got $got, want $want" >&2
        rm -rf "$stage"
        return 1
      fi
      mv "$stage/$file" "$dest"
      rm -rf "$stage"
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
        tally fetch ${lib.escapeShellArgs [m.repo m.rev m.file m.dest m.sha256]} ${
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
