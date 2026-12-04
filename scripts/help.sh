#!/usr/bin/env bash
# show the help page

# glow's background detection fails under yazi's shell, so follow the macOS
# appearance like the .md previewer does (dark when `defaults` is unavailable)
s=dark
defaults read -g AppleInterfaceStyle >/dev/null 2>&1 || { command -v defaults >/dev/null && s=light; }
glow -s "$s" "${YAZI_CONFIG_HOME:-$HOME/.config/yazi}/help.md"
"$(dirname "$0")/pause.sh"
