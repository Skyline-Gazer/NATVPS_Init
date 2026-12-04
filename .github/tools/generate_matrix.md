---
schema_version: 1
script: generate_matrix.py
summary: "Generate compatibility test matrix"
language: python
platforms: ["GitHub-hosted Linux"]
entrypoint: "python3 .github/tools/generate_matrix.py"
arguments: []
interaction: none
non_interactive: true
silent: false
dependencies:
  - {name: "Python", version: "3.10+ target", required_for: "execution"}
  - {name: "PyYAML", version: "6.0.2 CI pin", required_for: "metadata"}
  - {name: "Git", version: "unverified", required_for: "tracked paths"}
privileges: "CI runner user"
side_effects: []
validation:
  status: unverified
  tested_versions: []
  evidence: []
---

# Generate compatibility test matrix

Reads tracked scripts and their Markdown documents. Emits JSON to stdout. Unsupported providers, missing tests and empty matrices fail. No arguments, no silent mode. The allowlist controls OS versions and runner labels. Test helpers under tests/ and .github/tools/ are not production scripts.
