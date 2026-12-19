REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fake_root_init() {
    FAKE_ROOT="$BATS_TEST_TMPDIR/root"
    FAKE_BIN="$BATS_TEST_TMPDIR/bin"
    mkdir -p "$FAKE_ROOT" "$FAKE_BIN"
    mkdir -p "$FAKE_ROOT/etc/apt/sources.list.d" "$FAKE_ROOT/etc/apt/preferences.d"
    mkdir -p "$FAKE_ROOT/usr/local/bin" "$FAKE_ROOT/mnt/NAS2" "$FAKE_ROOT/home/pc"
    PATH="$FAKE_BIN:$PATH"
    export FAKE_ROOT FAKE_BIN PATH
}

stub() {
    local name="$1"
    cat > "$FAKE_BIN/$name"
    chmod +x "$FAKE_BIN/$name"
}

stub_sudo() {
    stub sudo <<'EOF'
#!/bin/bash
args=()
for a in "$@"; do
    case "$a" in
        /*) args+=("$FAKE_ROOT$a") ;;
        *) args+=("$a") ;;
    esac
done
exec "${args[@]}"
EOF
}

stub_apt() {
    stub apt-get <<'EOF'
#!/bin/bash
echo "apt-get $*" >> "$BATS_TEST_TMPDIR/calls.log"
EOF
    stub dpkg <<'EOF'
#!/bin/bash
echo "dpkg $*" >> "$BATS_TEST_TMPDIR/calls.log"
case "$1 $2" in
    "-s brave-browser") exit 0 ;;
esac
exit 1
EOF
}

stub_nas() {
    stub mountpoint <<'EOF'
#!/bin/bash
exit 0
EOF
    stub stat <<'EOF'
#!/bin/bash
exit 0
EOF
    stub timeout <<'EOF'
#!/bin/bash
shift
exec "$@"
EOF
}
