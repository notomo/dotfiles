#!/bin/bash
set -eu
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/app"
touch "$HOME/.sudo_as_admin_successful"

mkdir -p "$HOME/.config/nvim"

DOTFILES_DIR="$HOME/dotfiles"
if [ ! -d "$DOTFILES_DIR" ]; then
  git clone https://github.com/notomo/dotfiles.git "$DOTFILES_DIR"
fi

ln -sf "$DOTFILES_DIR/vim/lua" "$HOME/.config/nvim/lua"
ln -sf "$DOTFILES_DIR/vim/lua/notomo/init.lua" "$HOME/.config/nvim/init.lua"
mkdir -p "$HOME/.config/mise"
ln -sf "$DOTFILES_DIR/mise/config.toml" "$HOME/.config/mise/config.toml"
ln -sf "$DOTFILES_DIR/mise/mise.lock" "$HOME/.config/mise/mise.lock"
command -v mise &>/dev/null && mise trust "$DOTFILES_DIR" >/dev/null 2>&1 || true
ln -sf "$DOTFILES_DIR/tool/.procs.toml" "$HOME/.procs.toml"
mkdir -p "$HOME/.config/wezterm"
ln -sf "$DOTFILES_DIR/tool/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua"
if command -v gcp &>/dev/null; then CP=gcp; else CP=cp; fi
# copy instead of symlink: npm writes auth tokens into ~/.npmrc
"$CP" --update=none "$DOTFILES_DIR/tool/.npmrc" "$HOME/.npmrc"
# copy instead of symlink: Claude Code rewrites its settings.json
mkdir -p "$HOME/.claude"
"$CP" --update=none "$DOTFILES_DIR/tool/claude_sample.json" "$HOME/.claude/settings.json"
"$CP" --update=none "$DOTFILES_DIR/vim/lua/notomo/local/local.lua.sample" "$DOTFILES_DIR/vim/lua/notomo/local/local.lua"
mkdir -p "$HOME/.config/karabiner"
"$CP" --update=none "$DOTFILES_DIR/setup/mac/karabiner.json" "$HOME/.config/karabiner/karabiner.json"
