#!/usr/bin/env bats

load ../helpers

setup() {
    fake_root_init
    stub_sudo
    stub apt <<'EOF'
#!/bin/bash
echo "apt $*" >> "$BATS_TEST_TMPDIR/calls.log"
EOF
    stub apt-get <<'EOF'
#!/bin/bash
echo "apt-get $*" >> "$BATS_TEST_TMPDIR/calls.log"
EOF
    stub curl <<'EOF'
#!/bin/bash
echo "curl $*" >> "$BATS_TEST_TMPDIR/calls.log"
EOF
    stub dpkg <<'EOF'
#!/bin/bash
echo "dpkg $*" >> "$BATS_TEST_TMPDIR/calls.log"
if [ "$1" = "-s" ] && [ "$2" = "$EXPECTED_PKG" ]; then
    exit 0
fi
exit 1
EOF
    : > "$BATS_TEST_TMPDIR/calls.log"
}

@test "apt app scripts skip when their package is installed" {
    local script pkg count=0
    for script in "$REPO_ROOT"/os-provision/apps/*.sh; do
        grep -q 'dpkg -s ' "$script" || continue
        pkg="$(grep -oE 'dpkg -s "?[a-z0-9][a-z0-9+.-]*' "$script" | head -1 | sed 's/^dpkg -s //' | tr -d '"')"
        [ -n "$pkg" ]
        : > "$BATS_TEST_TMPDIR/calls.log"
        run env EXPECTED_PKG="$pkg" bash "$script"
        [ "$status" -eq 0 ] || { echo "failed: $script" >&3; return 1; }
        run grep -nE '(apt|apt-get) .*install' "$BATS_TEST_TMPDIR/calls.log"
        [ "$status" -ne 0 ] || { echo "reinstalled: $script" >&3; return 1; }
        count=$((count + 1))
    done
    [ "$count" -gt 0 ]
}

@test "binary app scripts skip when their binary is present" {
    local script name count=0
    for script in "$REPO_ROOT"/os-provision/apps/*.sh; do
        grep -q 'command -v ' "$script" || continue
        name="$(grep -oE 'command -v [a-z0-9][a-z0-9_-]*' "$script" | head -1 | awk '{print $3}')"
        [ -n "$name" ]
        printf '#!/bin/bash\nexit 0\n' > "$FAKE_BIN/$name"
        chmod +x "$FAKE_BIN/$name"
        : > "$BATS_TEST_TMPDIR/calls.log"
        run bash "$script"
        [ "$status" -eq 0 ] || { echo "failed: $script" >&3; return 1; }
        run grep -nE '(apt|apt-get) .*install|curl ' "$BATS_TEST_TMPDIR/calls.log"
        [ "$status" -ne 0 ] || { echo "reinstalled: $script" >&3; return 1; }
        count=$((count + 1))
    done
    [ "$count" -gt 0 ]
}
