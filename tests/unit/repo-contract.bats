#!/usr/bin/env bats

load ../helpers

@test "no vim plugin directories are tracked" {
    run bash -c "cd '$REPO_ROOT' && git ls-files | grep 'plugged/' || true"
    [ -z "$output" ]
}

@test "local repository uses the trixie codename everywhere" {
    run grep -n 'bookworm' os-provision/commands/local-repo.sh package-manager/apt/distributions package-manager/apt/sync.sh
    [ "$status" -ne 0 ]
}

@test "generated apt release origin matches the local repo pin" {
    run grep -n 'APT::FTPArchive::Release::Origin=Debtorchy-Local' os-provision/commands/build-iso.sh
    [ "$status" -eq 0 ]
}

@test "first boot service runs the full provisioning script" {
    run grep -nE 'MAIN_SCRIPT=.*/main\.sh$' os-provision/firstboot/debtorchy-firstboot.service
    [ "$status" -eq 0 ]
}

@test "keepass database sync has the correct extension" {
    run grep -n 'main.kbdx' os-provision/commands/sync-s.sh
    [ "$status" -ne 0 ]
}

@test "preseed contains autonomous install essentials" {
    grep -q 'd-i passwd/root-password password' iso/preseed.cfg
    grep -q 'd-i pkgsel/include string' iso/preseed.cfg
    grep -q 'preseed/late_command' iso/preseed.cfg
    grep -q '@@NAS_CREDS@@' iso/preseed.cfg
}

@test "firstboot does not redefine main status from a negated command" {
    run grep -n 'if ! bash "$MAIN_SCRIPT"' os-provision/firstboot/firstboot.sh
    [ "$status" -ne 0 ]
}
