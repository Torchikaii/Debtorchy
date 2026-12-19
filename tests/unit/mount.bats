#!/usr/bin/env bats

load ../helpers

setup() {
    fake_root_init
    HOME="$FAKE_ROOT/home/pc"
    export HOME
    stub_sudo
    stub mountpoint <<'EOF'
#!/bin/bash
exit 1
EOF
    stub mount <<'EOF'
#!/bin/bash
exit 1
EOF
}

@test "no tty does not write smb credentials" {
    run bash -c "HOME='$HOME' source '$REPO_ROOT/os-provision/commands/mount.sh'; echo NAS_MOUNTED=\$NAS_MOUNTED"
    [ "$status" -eq 0 ]
    [ ! -f "$HOME/.smbcredentials-nas2" ]
    [[ "$output" == *"NAS_MOUNTED=false"* ]]
}

@test "unreachable nas is treated as unavailable" {
    printf 'username=test\npassword=test\n' > "$HOME/.smbcredentials-nas2"
    run bash -c "HOME='$HOME' source '$REPO_ROOT/os-provision/commands/mount.sh'; echo NAS_MOUNTED=\$NAS_MOUNTED"
    [ "$status" -eq 0 ]
    [[ "$output" == *"NAS_MOUNTED=false"* ]]
}
