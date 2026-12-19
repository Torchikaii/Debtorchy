#!/usr/bin/env bats

load ../helpers

setup() {
    fake_root_init
    PRESEED="$BATS_TEST_TMPDIR/preseed.cfg"
    cat > "$PRESEED" <<'EOF'
d-i passwd/root-password password admin
d-i passwd/root-password-again password admin
d-i passwd/user-password password admin
d-i passwd/user-password-again password admin
d-i preseed/late_command string \
    @@NAS_CREDS@@\
    echo done
EOF
    BAKER="$REPO_ROOT/os-provision/commands/bake-preseed.py"
}

@test "passwords and nas credentials are baked into preseed" {
    run env ROOT_PASS=rootpw PC_PASS=pcpw NAS_USER=nasuser NAS_PASS=naspass python3 "$BAKER" "$PRESEED"
    [ "$status" -eq 0 ]
    grep -q '^d-i passwd/root-password password rootpw$' "$PRESEED"
    grep -q '^d-i passwd/user-password password pcpw$' "$PRESEED"
    grep -q "printf 'username=%s\\\\npassword=%s\\\\n' 'nasuser' 'naspass'" "$PRESEED"
    run grep -n '@@NAS_CREDS@@' "$PRESEED"
    [ "$status" -ne 0 ]
}

@test "missing nas credentials remove the placeholder line" {
    run env ROOT_PASS=rootpw PC_PASS=pcpw python3 "$BAKER" "$PRESEED"
    [ "$status" -eq 0 ]
    run grep -n '@@NAS_CREDS@@' "$PRESEED"
    [ "$status" -ne 0 ]
    grep -q 'echo done' "$PRESEED"
}

@test "single quotes in nas credentials are shell escaped" {
    run env ROOT_PASS=rootpw PC_PASS=pcpw NAS_USER="o'brien" NAS_PASS="p'ass" python3 "$BAKER" "$PRESEED"
    [ "$status" -eq 0 ]
    grep -q "'o'\\\\''brien'" "$PRESEED"
    grep -q "'p'\\\\''ass'" "$PRESEED"
}

@test "password ending in backslash is rejected" {
    run env ROOT_PASS='bad\' PC_PASS=pcpw python3 "$BAKER" "$PRESEED"
    [ "$status" -ne 0 ]
    grep -q '^d-i passwd/root-password password admin$' "$PRESEED"
}
