#!/usr/bin/env bash
# Manage skill links from this checkout. Built-ins and plugin caches stay with their owners.
set -euo pipefail
REPO="$(dirname "$(realpath "$0")")"
targets=()
only=()
action=link
while (($#)); do
  case "$1" in
    --claude|--codex|--pi|--roam) targets+=("${1#--}");;
    --list|--status|--remove) action=${1#--};;
    -h|--help) echo 'integrate.sh [--claude] [--codex] [--pi] [--roam] [--list|--status|--remove] [names ...]'; exit 0;;
    -*) echo "Unknown option: $1" >&2; exit 2;;
    *) only+=("$1");;
  esac
  shift
done
((${#targets[@]})) || targets=(claude codex pi roam)
declare -A source_dirs=()
wanted() {
  ((${#only[@]})) || return 0
  local item
  for item in "${only[@]}"; do [[ $item == "$1" ]] && return 0; done
  return 1
}
while IFS= read -r -d '' file; do
  dir=${file%/*}
  parent=${dir%/*}
  while [[ $parent != "$REPO" && $parent != / ]]; do
    [[ ! -f "$parent/SKILL.md" ]] || continue 2
    parent=${parent%/*}
  done
  name=$(awk 'NR==1&&$0=="---"{fm=1;next} fm&&$0=="---"{exit}
    fm&&/^name:[ \t]*/{sub(/^name:[ \t]*/,"");gsub(/^["\047]|["\047]$/,"");print;exit}' "$file")
  name=${name:-${dir##*/}}
  [[ $name =~ ^[a-zA-Z0-9][a-zA-Z0-9._-]*$ ]] || { echo "Invalid name: $file" >&2; exit 1; }
  # Keep retired integrations available for reference without loading them into agents.
  case "$name" in kanban-multi-agent|mordred-hermes-setup|slack-image-upload) continue;; esac
  wanted "$name" || continue
  [[ -z ${source_dirs[$name]+exists} ]] || { echo "Duplicate skill: $name" >&2; exit 1; }
  source_dirs[$name]=$dir
done < <(find "$REPO" \( -name .git -o -path "$REPO/local/inactive" -o -name node_modules \) -prune -o -type f -name SKILL.md -print0)
for name in "${only[@]}"; do
  [[ -n ${source_dirs[$name]+exists} ]] || { echo "No active skill: $name" >&2; exit 1; }
done
mapfile -t names < <(printf '%s\n' "${!source_dirs[@]}" | LC_ALL=C sort)
if [[ $action == list ]]; then
  for name in "${names[@]}"; do printf '%s\t%s\n' "$name" "${source_dirs[$name]#"$REPO/"}"; done
  exit 0
fi
errors=0
for target in "${targets[@]}"; do
  case "$target" in
    claude) base=${CLAUDE_SKILLS_DIR:-"$HOME/.claude/skills"};;
    codex) base=${CODEX_SKILLS_DIR:-"$HOME/.codex/skills"};;
    pi) base=${PI_SKILLS_DIR:-"$HOME/.pi/agent/skills"};;
    roam) base=${ROAM_SKILLS_DIR:-"$HOME/.config/pi/skills"};;
  esac
  [[ $action != link ]] || mkdir -p "$base"
  for name in "${names[@]}"; do
    src=${source_dirs[$name]}
    path="$base/$name"
    state=missing
    if [[ -L $path && $(readlink "$path") == "$src" ]]; then
      state=linked
      if [[ $action == remove ]]; then unlink "$path"; state=removed; fi
    elif [[ -L $path || -e $path ]]; then
      state=conflict
      echo "Preserved existing path: $path" >&2
      errors=1
    elif [[ ( $target == pi || $target == codex ) && "$HOME/.agents/skills/$name" -ef "$src" ]]; then
      state=shared
    elif [[ $action == link ]]; then
      ln -s "$src" "$path"
      state=linked
    fi
    printf '%s\t%s\t%s\n' "$target" "$name" "$state"
  done
done
exit "$errors"
