#!/usr/bin/env bats

load ../helpers

setup() {
    fake_root_init
    HOME="$FAKE_ROOT/home/pc"
    export HOME
    : > "$HOME/.smbcredentials-nas2"
    NAS_PACKAGES="$FAKE_ROOT/nas/packages"
    export NAS_PACKAGES
    mkdir -p "$NAS_PACKAGES/binaries/brave"
    : > "$NAS_PACKAGES/binaries/brave/brave.deb"
    stub_sudo
    stub_apt
    stub_nas
}

@test "local apt source uses trixie" {
    run bash "$REPO_ROOT/os-provision/commands/local-repo.sh"
    [ "$status" -eq 0 ]
    grep -q 'trixie' "$FAKE_ROOT/etc/apt/sources.list.d/debtorchy-local.list"
    run grep -n 'bookworm' "$FAKE_ROOT/etc/apt/sources.list.d/debtorchy-local.list"
    [ "$status" -ne 0 ]
}

@test "local apt pin prefers Debtorchy-Local" {
    run bash "$REPO_ROOT/os-provision/commands/local-repo.sh"
    [ "$status" -eq 0 ]
    grep -q 'o=Debtorchy-Local' "$FAKE_ROOT/etc/apt/preferences.d/debtorchy-local"
    grep -q 'Pin-Priority: 900' "$FAKE_ROOT/etc/apt/preferences.d/debtorchy-local"
}

@test "cached brave is not reinstalled when already present" {
    run bash "$REPO_ROOT/os-provision/commands/local-repo.sh"
    [ "$status" -eq 0 ]
    run grep -n 'dpkg -i' "$BATS_TEST_TMPDIR/calls.log"
    [ "$status" -ne 0 ]
}
