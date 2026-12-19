#!/bin/bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_ROOT"

echo "== shellcheck =="
mapfile -t scripts < <(find os-provision package-manager tests -name '*.sh' -type f | sort)
shellcheck -S warning "${scripts[@]}"

echo "== bats =="
bats tests/unit
