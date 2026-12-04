# Branch protection

## Default branch
Settings → General → Default branch: dev. GitHub 默认 PR base 因此可能是 dev；发布 PR 必须显式选择 base=main, compare=dev。main 规则必须匹配 main 字面名称，而非默认分支。

## main
Settings → Rules → Rulesets → New branch ruleset.
- Name: protect-main; Enforcement: Active; Target: Include by pattern: main; Bypass list: empty.
- Require a pull request before merging: 1 required approval; dismiss stale approvals; require approval of most recent reviewable push; require conversation resolution. Code owner review off.
- Require status checks: script-docs and release-source (GitHub Actions), CodeRabbit (CodeRabbit app), Sourcery (select exact published status and app after installation/first review), and Devin Review if enabled (select its published status and source). Require branches up to date.
- Restrict deletions; block force pushes. Restrict updates/creations off; require linear history off. Use merge commit for dev → main; do not delete dev.
- Repo Settings → General → Pull Requests: allow merge commits; automatic merge off; automatic head branch deletion off.
- CodeRabbit automatic approvals on; author-triggered approval off; fail commit status on error. A CodeRabbit check can pass when skipped or rate limited; the actual approval on the latest commit is necessary. No self-approval, no bypass.
- Verify all enabled review bots actually reviewed the latest commit. Each valid review comment must be fixed and confirmed by the original reviewer; false positives need evidence and reviewer confirmation. Resolve threads only after confirmation. A successful status can mean analysis completed with findings; neutral/skipped can satisfy GitHub checks. Require CodeRabbit approval plus all bot checks and conversation resolution, and manually verify each bot's latest review outcome before Owner-authorized merge. Do not merge if any reviewer is rate limited, skipped, absent, or has unconfirmed findings. GitHub rulesets cannot guarantee semantic correctness of fixes or restrict who resolves threads; do not treat native rules as proof of reviewer confirmation.

## dev
Optional separate ruleset protect-dev: Active, target dev, block force pushes, restrict deletions, no PR requirement or required status checks (direct pushes permitted). Keep bypass list empty.

References:
- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets
- https://docs.coderabbit.ai/pr-reviews/approval-policies
- https://docs.coderabbit.ai/pr-reviews/status-check
