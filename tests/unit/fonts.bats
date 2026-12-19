#!/usr/bin/env bats

load ../helpers

setup() {
    fake_root_init
    HOME_DIR="$FAKE_ROOT/home/pc"
    export HOME_DIR
    mkdir -p "$HOME_DIR/repos/Debtorchy/os-provision/assets/fonts"
}

@test "font directory symlink is created when target parent is missing" {
    run bash "$REPO_ROOT/os-provision/fonts.sh"
    [ "$status" -eq 0 ]
    [ -L "$HOME_DIR/.local/share/fonts" ]
    [ "$(readlink "$HOME_DIR/.local/share/fonts")" = "$HOME_DIR/repos/Debtorchy/os-provision/assets/fonts" ]
}

@test "fonts script is safe to re-run" {
    bash "$REPO_ROOT/os-provision/fonts.sh"
    run bash "$REPO_ROOT/os-provision/fonts.sh"
    [ "$status" -eq 0 ]
}
