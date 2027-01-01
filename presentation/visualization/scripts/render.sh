#!/usr/bin/env bash
set -euo pipefail
[[ $# == 1 && $1 == *.puml && -f $1 ]] || { echo 'Usage: render.sh FILE.puml' >&2; exit 2; }
src=$(realpath "$1")
out=${src%.puml}.png
tmp=$(mktemp "$out.XXXXXX")
trap 'rm -f "$tmp"' EXIT
cd "$(dirname "$src")"
if command -v plantuml >/dev/null; then cmd=(plantuml)
elif command -v nix-shell >/dev/null; then cmd=(nix-shell -p plantuml graphviz --run 'plantuml -charset UTF-8 -nometadata -tpng -pipe')
else echo 'Install PlantUML and Graphviz' >&2; exit 1; fi
if [[ ${cmd[0]} == plantuml ]]; then cmd+=(-charset UTF-8 -nometadata -tpng -pipe); fi
"${cmd[@]}" < "$src" > "$tmp"
[[ $(head -c 8 "$tmp" | od -An -tx1 | tr -d ' ') == 89504e470d0a1a0a ]]
mv "$tmp" "$out"
printf '%s\n' "$out"
