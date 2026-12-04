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

      declare -A previous
      frame="" st="" busy=0 running=0 dt=1 last=0 ingress=-1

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

      state() {
        local dest=$1 want=$2 now total pct speed seconds stage base
        if [ -d "$(dirname "$dest")" ] && [ ! -x "$(dirname "$dest")" ]; then
          st="unreadable, run as root"
        elif [ -f "$dest" ] && [ "$(cat "$dest.ok" 2>/dev/null)" = "$want" ]; then
          st="ok $(human "$(stat -c %s "$dest")")"
        elif [ -f "$dest" ]; then
          st="present, hash not checked yet"
        elif [ -d "$(dirname "$dest")/.fetch-$(basename "$dest")" ] && [ "$running" = 0 ]; then
          st="interrupted, restarts from zero"
        elif [ -d "$(dirname "$dest")/.fetch-$(basename "$dest")" ]; then
          busy=1
          stage=$(dirname "$dest")/.fetch-$(basename "$dest")
          base=$(cat "$stage/ingress" 2>/dev/null || echo "")
          total=$(cat "$stage/size" 2>/dev/null || echo 0)
          if [ -z "$base" ]; then
            st="downloading, starting"
          elif [ "$base" -lt 0 ] || [ "$ingress" -lt 0 ]; then
            st="downloading, received bytes unavailable (IP accounting is off)"
          else
            now=$((ingress - base))
            if [ "$now" -lt 0 ]; then now=0; fi
            if [ "$total" -gt 0 ] && [ "$now" -gt "$total" ]; then now=$total; fi
            if [ "$total" -gt 0 ]; then
              pct=$((now * 100 / total))
              st="downloading $(bar "$pct") $(printf '%3d' "$pct")%  $(human "$now") received of $(human "$total")"
              if [ "$watch" = 1 ] && [ "''${previous[$dest]:-$now}" -lt "$now" ]; then
                speed=$(((now - previous[$dest]) / dt))
                seconds=$(((total - now) / (speed > 0 ? speed : 1)))
                st+="  $(human "$speed")/s  ETA $(printf '%d:%02d:%02d' $((seconds / 3600)) $((seconds % 3600 / 60)) $((seconds % 60)))"
              fi
            else
              st="downloading $(human "$now") received"
            fi
            previous[$dest]=$now
          fi
        elif [ -s "$dest.state" ]; then
          read -r st < "$dest.state" || :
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
        ingress=-1
        frame="" busy=0
        dt=$((SECONDS - last))
        if [ "$dt" -lt 1 ]; then dt=1; fi
        last=$SECONDS
        while IFS='=' read -r key value; do
          case "$key" in
            ActiveState) active=$value ;;
            SubState) sub=$value ;;
            IPIngressBytes) ingress=-1; if [[ "$value" =~ ^[0-9]{1,18}$ ]]; then ingress=$value; fi ;;
          esac
        done < <(systemctl show llama-models-fetch.service --property=ActiveState,SubState,IPIngressBytes 2>/dev/null || :)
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
        if [ "$running" = 0 ] && [ "$busy" = 0 ]; then exit 0; fi
        sleep "$interval"
      done
    '';
  }
