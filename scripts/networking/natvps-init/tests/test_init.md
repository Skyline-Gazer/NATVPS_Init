---
schema_version: 1
script: test_init.sh
summary: "NAT VPS installation and update E2E test"
language: shell
platforms: ["Disposable Alpine OpenRC VM"]
entrypoint: "sh tests/test_init.sh"
arguments: []
interaction: none
non_interactive: true
silent: false
dependencies:
  - {name: "Alpine BusyBox and OpenRC", version: "unverified", required_for: "guest"}
  - {name: "expect", version: "unverified", required_for: "TTY automation"}
  - {name: "Python 3", version: "unverified", required_for: "local HTTP fixture"}
  - {name: "curl and jq", version: "unverified", required_for: "HTTP assertions and config"}
  - {name: "Xray-core", version: "v26.7.11 and v26.9.9 test targets", required_for: "install and update"}
privileges: "root in disposable VM only"
side_effects: ["Installs packages and Xray; creates accounts and files; starts services and local HTTP/SOCKS listeners"]
validation:
  status: unverified
  tested_versions: []
  evidence: []
---

# NAT VPS installation and update E2E test

Run only in a clean, disposable VM as root. No arguments or silent mode. Invokes actual interactive installer, verifies service/config/permissions, verifies the local HTTP fixture is ready, makes a real local proxy request, upgrades Xray, verifies credentials and proxy, rejects reinstall. External TLS probes and release downloads require network. Does not test provider NAT, real public IPv6 ingress, SNI reconfiguration, self-update or fault-injection rollback; those are not verified. No secrets printed.
