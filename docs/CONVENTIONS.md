# Script documentation

## Layout

脚本存放于 scripts/<category>/，多文件脚本可再建独立目录。仓库校验工具放在 .github/tools/。不预建空分类。CI 扫描 Git 已跟踪文件；禁止脚本绕过规定目录，禁止符号链接。每个脚本都必须拥有同目录 `<stem>.md`，例如 a.sh → a.md、a.py → a.md；同目录不得有相同 stem 的脚本。扩展名无关的 shebang 脚本也须配对。新语言或扩展名应同步扩展校验器。

## Required YAML front matter

使用 [模板](../templates/SCRIPT.md)。顶层字段必须完整，不允许以 null、空字符串或 TBD 代替。无参数/依赖/副作用时使用 []；未验证的版本使用 unverified。使用普通 UTF-8 Markdown。字段定义：

| Field | Type / meaning |
| --- | --- |
| schema_version | integer, 1 |
| script | exact sibling filename |
| summary | nonempty string |
| language | nonempty string |
| platforms | nonempty list of supported OS/architecture strings |
| entrypoint | invocation example |
| arguments | list of objects: name, description, interactive (boolean); include positional args, commands and all flags, defaults/constraints in description |
| interaction | none / required / optional / mixed |
| non_interactive | true / false / partial; indicates ability to run without terminal, not merely without prompting |
| silent | boolean; true only if a supported silent/quiet invocation exists (document its exact behavior) |
| dependencies | list of objects: name, version, required_for; include interpreter, required tools/packages/services; unknown version unverified |
| privileges | required users/permissions |
| side_effects | list of concrete strings (files, network, service, destructive operations etc.) |
| validation | object with status, tested_versions, evidence |
 
validation.status: unverified / static / runtime / e2e. tested_versions is a list of strings identifying tested OS/runtime/dependency versions; evidence is a list of paths/URLs or reproducible evidence references. For unverified leave both lists empty; static requires evidence but may lack tested versions; runtime/e2e require both. Record test scope, date, results and limitations in the body; don't infer actual support from static checks.

## Required body

Explain purpose, complete usage and defaults, interaction/TTY/quiet behavior, dependency installation, privileges, effects (including network and secret exposure), verification and limitations. Use examples with placeholders, never real credentials. Document recovery/rollback where applicable. YAML is a concise index, not a replacement for the body.

## Enforcement

CI checks script/document pairing (including orphan documents that contain script metadata), YAML fields/types/enums, and recognized POSIX/Bash/Python syntax, including supported shebangs and case-insensitive extensions; review checks semantic accuracy and evidence. Update the index and companion in the same PR if behavior changes. Changes go to dev first; main accepts only reviewed dev → main PRs. CI cannot establish semantic correctness or actual runtime compatibility.

## Compatibility testing

Production scripts under scripts/ require testing.required: true, testing.type: e2e and nonempty testing.test_matrix. Each group specifies os, versions (strings), architectures, environment.type/provider, entrypoint (tracked tests/*.sh relative to the script directory), and timeout_seconds (10–1200). The versions and architectures form a Cartesian product. Test helpers under tests/ and CI tools under .github/tools/ require documentation and appropriate tests but not recursive E2E matrices. The checked-in allowlist supports Docker (Alpine, Ubuntu, Debian), GitHub-hosted Ubuntu VM, and QEMU Alpine OpenRC VM. Unknown environments, including bare-metal, fail rather than skip. Expand the reviewed allowlist for additional environments. Never point public PRs at personal infrastructure.

Run all declared combinations on release PRs; no continue-on-error. Required check: compatibility-tests. Test targets are not confirmed supported until successful CI for the reviewed commit. Record workflow run, OS and architecture, actual dependency versions, commands, scope and exclusions. E2E must invoke the script and assert outcomes, not just syntax or --help. Do not shrink the matrix to hide failures. No secrets or production systems.

Architecture reference: https://e2e.com/blog/write-a-test-once-run-it-anywhere and https://e2e.com/blog/test-your-macos-app-with-e2e. Adopt separation of targets, environment provisioning, actual actions, deterministic assertions and reports; no dependency on e2e.com's GUI engine for CLI tests. For future native macOS GUI tests, evaluate @e2e-dev/desktop (experimental, permissions and exact version pin required); do not claim it works on GitHub-hosted macOS until verified.
