# Tests

`bash tests/run.sh` runs:

1. **shellcheck** on all shell scripts (`-S warning`, so style notes are ignored).
2. **bats** unit tests in `tests/unit/`.

The tests do not need root, a NAS, or network access. Privileged commands
(`sudo`, `apt-get`, `dpkg`, `mount`, `systemctl`, `reboot`) are stubbed in
`tests/helpers.bash`, and writes under `/etc` and `/usr/local` are redirected
into a temporary fake root.

Layers:

- `repo-contract.bats` — static invariants: codename consistency, apt pin vs
  generated release origin, first-boot target, file extensions, preseed keys.
- `local-repo.bats` — offline apt source, pin priority, cached-brave idempotency.
- `firstboot.bats` — failed provisioning leaves the service enabled; success
  disables it and reboots.
- `dotfiles.bats` / `fonts.bats` — symlink creation and re-run safety.
- `mount.bats` — no credentials written without a TTY; unreachable NAS is
  treated as unavailable.

## Manual end-to-end

`bash tests/e2e/build-iso.sh` builds the real ISO and validates its BIOS/UEFI
boot catalog, preseed, apt release metadata, and bundled provisioning scripts.
It needs git-lfs objects, `xorriso`, and sudo. Full VM boot testing is not yet
automated; see `docs/build-iso.md`.
