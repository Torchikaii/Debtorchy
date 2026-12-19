#!/usr/bin/env bats

load ../helpers

setup() {
    fake_root_init
    HOME_DIR="$FAKE_ROOT/home/pc"
    export HOME_DIR
    local dotfiles="$HOME_DIR/repos/Debtorchy/os-provision/dotfiles"
    mkdir -p "$dotfiles/alacritty" "$dotfiles/bash" "$dotfiles/vim/.vim" "$dotfiles/i3"
    mkdir -p "$dotfiles/polybar" "$dotfiles/picom" "$dotfiles/opencode/themes"
    mkdir -p "$dotfiles/starship" "$dotfiles/x"
    touch "$dotfiles/alacritty/alacritty.toml" "$dotfiles/bash/.bashrc" "$dotfiles/vim/.vimrc"
    touch "$dotfiles/i3/config" "$dotfiles/polybar/config" "$dotfiles/picom/picom.conf"
    touch "$dotfiles/opencode/opencode.json" "$dotfiles/opencode/tui.json"
    touch "$dotfiles/starship/starship.toml" "$dotfiles/x/xinitrc"
}

@test "dotfiles are symlinked into the target home" {
    run bash "$REPO_ROOT/os-provision/dotfiles.sh"
    [ "$status" -eq 0 ]
    [ -L "$HOME_DIR/.bashrc" ]
    [ -L "$HOME_DIR/.config/i3/config" ]
    [ -L "$HOME_DIR/.config/opencode/opencode.json" ]
    [ -L "$HOME_DIR/.vim" ]
    [ "$(readlink "$HOME_DIR/.bashrc")" = "$HOME_DIR/repos/Debtorchy/os-provision/dotfiles/bash/.bashrc" ]
}

@test "dotfiles script is safe to re-run" {
    bash "$REPO_ROOT/os-provision/dotfiles.sh"
    run bash "$REPO_ROOT/os-provision/dotfiles.sh"
    [ "$status" -eq 0 ]
}
