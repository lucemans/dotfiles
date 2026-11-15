{
  pkgs,
  harnesses,
  toolsets,
  sandbox,
  worktreeBase,
}: let
  manifest = pkgs.writeText "agent-harnesses.json" (builtins.toJSON harnesses);
  toolsetManifest = pkgs.writeText "agent-toolsets.json" (builtins.toJSON (map (t: {inherit (t) name label glyph color blurb;}) toolsets));
in
  pkgs.writeShellApplication {
    name = "agent";
    runtimeInputs = [pkgs.coreutils pkgs.curl pkgs.fzf pkgs.git pkgs.gnused pkgs.jq];
    excludeShellChecks = ["SC2016"];
    text = ''
      project="$(realpath "$PWD")"
      if [ "$project" = "$HOME" ] || [ "$project" = / ]; then
        echo "agent: refusing to sandbox $project" >&2
        exit 1
      fi

      harness=""
      key=""
      marks=""

      defs='
        def logos: [.[] | .logo, .profiles[]?.logo] | unique;
        def harness: .[] | select(.name == $harness);
        def entry: harness | if .profiles then .profiles[] | select("\($harness)/\(.name)" == $key) else . end;
      '

      query() {
        jq --arg harness "$harness" --arg key "$key" --arg marks "$marks" "''${@:1:$#-1}" "$defs''${!#}" "${manifest}"
      }

      load() {
        mapfile -d ''' "$1" < <(query -j "$2"' | .[] | . + "\u0000"')
      }

      # fzf rewrites 8-bit colours to legacy SGR codes, corrupting the image id; truecolor passes unchanged.
      rows() {
        query -r '
          logos as $logos
          | [if $harness == "" then .[] | . + {key: .name}
             else harness | .profiles[] | . + {key: "\($harness)/\(.name)"} end]
          | (map(.name | length) | max) as $width
          | .[]
          | .logo as $logo
          | (if $marks == "image"
             then "\u001b[38;2;1;0;\(($logos | index($logo)) + 1)m\udbfb\udeee\u0305\u0305\udbfb\udeee\u0305\u030d\u001b[39m"
             else "\u001b[38;2;\(.color)m\(.glyph) \u001b[0m" end) as $mark
          | "\(.key)\t\($mark)  \(.name)\(" " * ($width - (.name | length) + 2))\u001b[2m\(.blurb)\u001b[0m"'
      }

      toolset_rows() {
        jq -r '
          (map(.label | length) | max) as $width
          | .[]
          | "\(.name)\t\u001b[38;2;\(.color)m\(.glyph) \u001b[0m  \(.label)\(" " * ($width - (.label | length) + 2))\u001b[2m\(.blurb)\u001b[0m"
        ' ${toolsetManifest}
      }

      ready_marks() {
        if [ -n "$marks" ]; then
          return
        fi
        marks=glyph
        if [ -n "''${KITTY_WINDOW_ID:-}" ] || [ "''${HERDR_ENV:-}" = 1 ]; then
          marks=image
          while IFS=$'\t' read -r id logo; do
            printf '\033_Ga=T,U=1,i=%s,f=100,t=f,c=2,r=1,q=2;%s\033\134' \
              "$id" "$(printf '%s' "$logo" | base64 -w0)" >&2
          done < <(query -r 'logos | to_entries[] | "\(.key + 65537)\t\(.value)"')
        fi
      }

      pick() {
        fzf --ansi --delimiter='\t' --with-nth=2 --accept-nth=1 \
          --layout=reverse --cycle --height=~60% --border=rounded --border-label=" $1 " \
          --info=inline-right --pointer='▌' --prompt='  ' \
          --color=fg:-1,bg:-1,hl:#bd93f9,fg+:-1:regular,bg+:#3a3c4e,hl+:#ff79c6 \
          --color=border:#44475a,label:#6272a4,prompt:#8be9fd,pointer:#ff79c6,info:#6272a4 \
          "''${@:2}"
      }

      models() {
        curl -sS --fail --max-time 15 -H "Authorization: Bearer $(cat "$2")" "$1" |
          jq -r --arg prefix "$3" --arg qualify "$4" '
            [.data[].id]
            | map(select(startswith($prefix) and (contains("*") | not)))
            | sort
            | .[]
            | [$qualify + ., ltrimstr($prefix)]
            | @tsv
          '
      }

      resuming() {
        local arg
        for arg in "$@"; do
          case "$arg" in
            --resume | --resume=* | -r | --session | --session=* | --continue | -c | --fork | --fork=*) return 0 ;;
          esac
        done
        return 1
      }

      worktree_rows() {
        local field value path="" label row top first="" rest=""
        top="$(git rev-parse --show-toplevel)"
        while read -r field value; do
          case "$field" in
            worktree)
              path="$value"
              continue
              ;;
            branch) label="''${value#refs/heads/}" ;;
            detached) label="(detached)" ;;
            *) continue ;;
          esac
          if [ "$path" = "$top" ]; then
            printf -v first '%s\t%s  \033[2m%s\033[0m\n' "$PWD" "$label" "$path"
          else
            printf -v row '%s\t%s  \033[2m%s\033[0m\n' "$path" "$label" "$path"
            rest+="$row"
          fi
        done < <(git worktree list --porcelain)
        printf '%s%s+new\tnew worktree\n' "$first" "$rest"
      }

      pick_worktree() {
        local gitdir primary base choice name path
        gitdir="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 0
        primary="$(dirname "$gitdir")"
        choice="$(worktree_rows | pick worktree)" || exit 130
        if [ "$choice" != +new ]; then
          cd "$choice"
          return
        fi
        read -rp "  branch: " name
        if ! git check-ref-format --branch "$name" >/dev/null 2>&1; then
          echo "agent: '$name' is not a valid branch name" >&2
          exit 1
        fi
        base="${worktreeBase}"
        path="$base/''${name//\//-}"
        if git show-ref --verify --quiet "refs/heads/$name"; then
          git worktree add "$path" "$name" >&2
        else
          git worktree add -b "$name" "$path" >&2
        fi
        cd "$path"
      }

      omp_session_file() {
        local ref="" file=""
        while [ "$#" -gt 0 ]; do
          case "$1" in
            --resume=* | --session=*) ref="''${1#*=}" ;;
            --resume | -r | --session) ref="''${2:-}" ;;
          esac
          shift
        done
        if [ -z "$ref" ] || [ "''${ref#-}" != "$ref" ]; then
          return 1
        fi
        if [ -f "$ref" ]; then
          file="$ref"
        else
          for file in "$HOME"/.omp/agent/sessions/*/*_"$ref"*.jsonl; do
            if [ -f "$file" ]; then
              break
            fi
          done
        fi
        if [ ! -f "$file" ]; then
          return 1
        fi
        printf '%s\n' "$file"
      }

      omp_session_key() {
        local file model
        file="$(omp_session_file "$@")" || return 1
        model="$(
          jq -rR 'fromjson? | select(.type == "model_change" and (.role // "default") == "default") | .model' "$file" |
            sed -n '$p'
        )"
        query -er --arg model "$model" '
          first(harness | .profiles[]
            | .catalog as $catalog
            | select(.modelRoles.default == $model
              or ($catalog != null and ($model | startswith($catalog.qualify + $catalog.prefix))))
            | "\($harness)/\(.name)")'
      }

      omp_session_toolsets() {
        local file
        file="$(omp_session_file "$@")" || return 0
        jq -rR 'fromjson? | select(.type == "custom" and .customType == "agent.toolsets") | .data.toolsets | join(" ")' "$file" |
          sed -n '$p'
      }

      interactive=false
      if [ -t 0 ] && [ -t 2 ]; then
        interactive=true
      fi

      harness="''${1:-}"
      if [ -n "$harness" ] && query -e 'any(.[]; .name == $harness)' >/dev/null; then
        shift
      else
        harness=""
        if ! $interactive; then
          echo "usage: agent [$(query -r '[.[].name] | join("|")')] [+toolset ...] [args...]" >&2
          exit 2
        fi
        ready_marks
        harness="$(rows | pick harness)" || exit 130
      fi

      toolsets=()
      explicit=false
      while [ -n "''${1:-}" ] && [ "''${1#+}" != "$1" ]; do
        toolsets+=("''${1#+}")
        explicit=true
        shift
      done

      key="$harness"
      if query -e 'harness | has("profiles")' >/dev/null; then
        if [ "$harness" = omp ] && session="$(omp_session_key "$@")"; then
          key="$session"
        elif $interactive; then
          ready_marks
          key="$(rows | pick "$harness")" || exit 130
        else
          key="$(query -r 'harness | "\(.name)/\(.profiles[0].name)"')"
        fi
      fi

      if ! $explicit; then
        if resuming "$@"; then
          if [ "$harness" = omp ]; then
            read -ra toolsets <<<"$(omp_session_toolsets "$@")"
          fi
        elif $interactive; then
          picked="$(toolset_rows | pick "toolsets, tab adds" --multi --bind 'start:select')" || exit 130
          mapfile -t toolsets <<<"$picked"
        fi
      fi

      extras=()
      for name in "''${toolsets[@]}"; do
        if ! jq -e --arg name "$name" 'any(.[]; .name == $name)' ${toolsetManifest} >/dev/null; then
          echo "agent: no toolset '$name', choose from: $(jq -r '[.[].name] | join(" ")' ${toolsetManifest})" >&2
          exit 2
        fi
        if [ "$name" != base ]; then
          extras+=("$name")
        fi
      done
      export AGENT_TOOLSETS="''${extras[*]}"
      plus=("''${extras[@]/#/+}")

      if $interactive && ! resuming "$@"; then
        pick_worktree
      fi

      start=()
      catalog=()
      if ! resuming "$@"; then
        load start 'entry | .start // []'
        load catalog 'entry | if .catalog then .catalog | [.url, .token, .prefix, .qualify] else [] end'
      fi

      if [ "''${#catalog[@]}" -gt 0 ]; then
        if ! $interactive; then
          echo "agent: $key picks its model interactively, so it needs a terminal" >&2
          exit 2
        fi
        mapfile -t options < <(models "''${catalog[@]}")
        if [ "''${#options[@]}" -eq 0 ]; then
          echo "agent: ''${catalog[0]} offers no ''${catalog[2]} models" >&2
          exit 1
        fi
        model="$(printf '%s\n' "''${options[@]}" | pick model)" || exit 130
        start=(--model "$model")
      fi

      if $interactive; then
        printf '\n  agent %s%s%s\n\n' "$key" "''${plus[*]:+ ''${plus[*]}}" "''${start[*]:+ ''${start[*]}}''${*:+ $*}" >&2
      fi

      command=()
      load command 'entry | .command'
      exec ${sandbox}/bin/agent-sandbox "''${command[@]}" "''${start[@]}" "$@"
    '';
  }
