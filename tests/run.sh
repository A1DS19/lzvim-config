#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
data=${XDG_DATA_HOME:-$HOME/.local/share}/nvim
export XDG_CONFIG_HOME=$work/config XDG_CACHE_HOME=$work/cache XDG_STATE_HOME=$work/state XDG_DATA_HOME=$work/data
mkdir -p "$work/config/nvim" "$work/data/nvim"
cp -R init.lua lua after snippets lazy*.json "$work/config/nvim/"
for dir in lazy lazy-rocks mason site; do
    ln -s "$data/$dir" "$work/data/nvim/$dir"
done
test -f "$data/lazy/LazyVim/lua/lazyvim/init.lua" || { echo "Install locked plugins first" >&2; exit 1; }
export NVIM_TEST_ROOT=$work
timeout 25 nvim --headless -i NONE -n -u tests/init.lua
