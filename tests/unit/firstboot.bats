#!/usr/bin/env bats

load ../helpers

setup() {
    fake_root_init
    stub systemctl <<'EOF'
#!/bin/bash
echo "systemctl $*" >> "$BATS_TEST_TMPDIR/calls.log"
EOF
    stub reboot <<'EOF'
#!/bin/bash
echo "reboot" >> "$BATS_TEST_TMPDIR/calls.log"
EOF
    stub chown <<'EOF'
#!/bin/bash
exit 0
EOF
}

@test "failed provisioning leaves the service enabled for retry" {
    local failing="$BATS_TEST_TMPDIR/failing.sh"
    printf '#!/bin/bash\nexit 1\n' > "$failing"
    chmod +x "$failing"

    run env MAIN_SCRIPT="$failing" bash "$REPO_ROOT/os-provision/firstboot/firstboot.sh"
    [ "$status" -eq 0 ]
    run grep -nE 'systemctl (disable|reboot)|reboot' "$BATS_TEST_TMPDIR/calls.log"
    [ "$status" -ne 0 ]
}

@test "successful provisioning disables the service and reboots" {
    local passing="$BATS_TEST_TMPDIR/passing.sh"
    printf '#!/bin/bash\nexit 0\n' > "$passing"
    chmod +x "$passing"

    run env MAIN_SCRIPT="$passing" bash "$REPO_ROOT/os-provision/firstboot/firstboot.sh"
    [ "$status" -eq 0 ]
    grep -q 'systemctl disable debtorchy-firstboot' "$BATS_TEST_TMPDIR/calls.log"
    grep -q 'reboot' "$BATS_TEST_TMPDIR/calls.log"
}
