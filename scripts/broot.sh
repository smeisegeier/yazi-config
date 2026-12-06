#!/bin/bash
# Open broot from yazi, with dates, permissions, git status and short dates (see broot.hjson).
# usage: broot.sh <path>        broot in the folder that contains <path> (k b)
#        broot.sh --in <dir>    broot in <dir> itself (opener on a folder)

into=false
if [ "$1" = "--in" ]; then
    into=true
    shift
fi

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 [--in] <file_or_directory>"
    exit 1
fi

path="$1"

if [ ! -e "$path" ]; then
    echo "'$path' not found."
    exit 1
fi

if $into && [ -d "$path" ]; then
    dir="$path"
else
    dir=$(dirname "$path")
fi

# --conf replaces broot's default config, so load the user's own config first, then ours on top
cfg_dir="${YAZI_CONFIG_HOME:-$HOME/.config/yazi}"
conf="$cfg_dir/scripts/broot.hjson"
for user_conf in "$HOME/.config/broot/conf.hjson" "$HOME/.config/broot/conf.toml"; do
    if [ -f "$user_conf" ]; then
        conf="$user_conf;$conf"
        break
    fi
done

# broot can't detect the background under yazi and falls back to its dark skin,
# so follow the macOS appearance instead: light mode loads our light skin.
# Without `defaults` (Linux, Windows) broot's own detection stays in charge.
if command -v defaults >/dev/null 2>&1 && ! defaults read -g AppleInterfaceStyle >/dev/null 2>&1; then
    conf="$conf;$cfg_dir/scripts/broot-light.hjson"
fi

broot --conf "$conf" "$dir"
