---
schema_version: 1
script: fixture.sh
summary: "Minimal fixture for compatibility provider tests"
language: shell
platforms: ["GitHub-hosted Linux", "Alpine container", "Alpine QEMU guest"]
entrypoint: "sh fixture.sh"
arguments: []
interaction: none
non_interactive: true
silent: false
dependencies:
  - {name: POSIX shell, version: "unverified", required_for: "execution"}
privileges: "Normal user; kill-init mode requires guest root"
side_effects: ["In term and hang modes sleeps until the caller's timeout or kill; kill-init terminates guest PID 1"]
validation:
  status: unverified
  tested_versions: []
  evidence: []
---

# Provider fixture

Infrastructure regression fixture, not a production script. `SCRIPTSBOX_FIXTURE_MODE` selects a behavior:

| Mode | Behavior |
| --- | --- |
| pass (default) | Prints `FIXTURE=PASS` and exits 0 |
| fail | Prints `FIXTURE=FAIL` and exits 3 |
| term | Ignores SIGTERM and sleeps up to 600 seconds |
| hang | Sleeps up to 600 seconds |
| kill-init | Terminates PID 1 inside a disposable guest |

The fixture is invoked only by `.github/tools/test_providers.sh` on GitHub Actions. It must not be added to a production script's test matrix. `run_compatibility.sh` rejects any mode outside this list. No credentials, files or network access are used.