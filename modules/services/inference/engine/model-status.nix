{
  lib,
  pkgs,
  systemd,
  dir,
}: files: let
  width = lib.foldl' lib.max 4 (map (f: lib.stringLength "${f.repo}/${f.file}") files);
in
  pkgs.writeShellApplication {
    name = "llama-models-status";
    runtimeInputs = [pkgs.coreutils systemd];
    text = ''
      interval=2
      watch=0
      case "''${1:-}" in
        "") ;;
        -w | --watch) watch=1 ;;
        *)
          echo "usage: llama-models-status [--watch]" >&2
          exit 2
          ;;
      esac

      frame="" st="" running=0

      human() {
        numfmt --to=iec-i --suffix=B "$1"
      }

      emit() {
        frame+="$1"$'\n'
      }

      bar() {
        local filled=$(($1 * 20 / 100)) done_cells empty_cells
        printf -v done_cells '%*s' "$filled" ""
        printf -v empty_cells '%*s' "$((20 - filled))" ""
        echo "[''${done_cells// /#}''${empty_cells// /-}]"
      }

      # The downloader that holds the data of a file: the record, or what is on disk when an
      # older run left no record.
      held_by() {
        local tool
        tool=$(cat "$1.job" 2> /dev/null || :)
        if [ -z "$tool" ]; then
          if [ -e "$1.part.aria2" ]; then
            tool=aria2
          elif [ -e "$1.curl" ]; then
            tool=curl
          elif [ -d "$(dirname "$1")/.fetch-$(basename "$1")" ]; then
            tool=hf
          fi
        fi
        echo "$tool"
      }

      state() {
        local dest=$1 want=$2 now total speed tool pct seconds word seen
        if [ -d "$(dirname "$dest")" ] && [ ! -x "$(dirname "$dest")" ]; then
          st="unreadable, run as root"
        elif [ -f "$dest" ] && [ "$(cat "$dest.ok" 2>/dev/null)" = "$want" ]; then
          st="ok $(human "$(stat -c %s "$dest")")"
        elif [ -f "$dest" ]; then
          st="present, hash not checked yet"
        elif [ "$running" = 1 ] && [ -f "$dest.progress" ]; then
          read -r now total speed tool < "$dest.progress" || :
          speed=''${speed:-0}
          pct=$((now * 100 / ''${total:-1}))
          word=""
          if [ "$tool" = hf ]; then word="written "; fi
          st="downloading with ''${tool:-?} $(bar "$pct") $(printf '%3d' "$pct")%  $word$(human "$now") of $(human "''${total:-0}")"
          if [ "$speed" -gt 0 ]; then
            seconds=$(((total - now) / speed))
            st+="  $(human "$speed")/s  ETA $(printf '%d:%02d:%02d' $((seconds / 3600)) $((seconds % 3600 / 60)) $((seconds % 60)))"
          fi
        elif [ -s "$dest.state" ]; then
          read -r st < "$dest.state" || :
        elif tool=$(held_by "$dest"); [ -n "$tool" ]; then
          if [ "$tool" = hf ]; then
            st="interrupted, restarts from zero with aria2"
          else
            now=0 total=0 seen=""
            if [ -f "$dest.progress" ]; then read -r now total _ seen < "$dest.progress" || :; elif [ -f "$dest.last" ]; then read -r now total _ seen < "$dest.last" || :; fi
            st="interrupted, continues with $tool"
            if [ "''${total:-0}" -gt 0 ] && [ "$seen" = "$tool" ]; then st="interrupted, resumes at $((now * 100 / total))% with $tool"; fi
          fi
        elif [ "$running" = 1 ]; then
          st="waiting"
        else
          st="missing"
        fi
      }

      row() {
        state "$2" "$3"
        emit "$(printf '%-${toString width}s  %s' "$1" "$st")"
      }

      render() {
        local active=unknown sub=unknown key value
        frame=""
        while IFS='=' read -r key value; do
          case "$key" in
            ActiveState) active=$value ;;
            SubState) sub=$value ;;
          esac
        done < <(systemctl show llama-models-fetch.service --property=ActiveState,SubState 2>/dev/null || :)
        running=0
        if [ "$sub" = running ] || { [ "$active" = activating ] && [ "$sub" != auto-restart ]; }; then running=1; fi
        emit "llama-models-fetch.service: $active ($sub)"
        emit "$(printf '%-${toString width}s  %s' FILE STATE)"
        ${lib.concatMapStrings (m: ''
          row ${lib.escapeShellArg "${m.repo}/${m.file}"} ${lib.escapeShellArg m.dest} ${m.sha256}
        '')
        files}
      }

      if [ ! -x ${lib.escapeShellArg dir} ]; then
        echo "cannot read ${dir}, run as root" >&2
        exit 1
      fi

      if [ "$watch" = 0 ]; then
        render
        printf '%s' "$frame"
        exit 0
      fi

      home="" eol="" rest=""
      if [ -t 1 ]; then
        home=$'\033[H' eol=$'\033[K' rest=$'\033[J'
        printf '\033[2J'
      fi
      while true; do
        render
        printf '%s%s%s' "$home" "''${frame//$'\n'/$eol$'\n'}" "$rest"
        if [ "$running" = 0 ]; then exit 0; fi
        sleep "$interval"
      done
    '';
  }
