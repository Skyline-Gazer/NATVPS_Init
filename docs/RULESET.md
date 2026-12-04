# Branch protection

## Default branch
Settings → General → Default branch: dev. GitHub 默认 PR base 因此可能是 dev；发布 PR 必须显式选择 base=main, compare=dev。main 规则必须匹配 main 字面名称，而非默认分支。

## main
Settings → Rules → Rulesets → New branch ruleset.
- Name: protect-main; Enforcement: Active; Target: Include by pattern: main; Bypass list: empty.
- Require a pull request before merging: 1 required approval; dismiss stale approvals; require approval of most recent reviewable push; require conversation resolution. Code owner review off.
- Require status checks: script-docs and release-source (GitHub Actions), CodeRabbit (CodeRabbit app); require branches up to date.
- Restrict deletions; block force pushes. Restrict updates/creations off; require linear history off. Use merge commit for dev → main; do not delete dev.
- Repo Settings → General → Pull Requests: allow merge commits; automatic merge off; automatic head branch deletion off.
- CodeRabbit automatic approvals on; author-triggered approval off; fail commit status on error. A CodeRabbit check can pass when skipped or rate limited; the actual approval on the latest commit is necessary. No self-approval, no bypass.
- Verify the first release PR gets an actual bot approval and all required checks before merging. If the installed bot cannot approve, stop and resolve its configuration/plan rather than lower required approvals.

## dev
Optional separate ruleset protect-dev: Active, target dev, block force pushes, restrict deletions, no PR requirement or required status checks (direct pushes permitted). Keep bypass list empty.

References:
- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets
- https://docs.coderabbit.ai/pr-reviews/approval-policies
- https://docs.coderabbit.ai/pr-reviews/status-check
