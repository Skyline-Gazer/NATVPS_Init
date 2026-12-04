# Main branch ruleset

GitHub → Settings → Rules → Rulesets → New branch ruleset.

- Name: protect-main; Enforcement: Active; Target: default branch (main).
- Bypass list: empty (including admins and bots).
- Require a pull request before merging; required approvals: 1 when an independent reviewer with write permission exists; dismiss stale approvals; require approval of most recent reviewable push; require conversation resolution.
- Restrict deletions; block force pushes. Do NOT enable Restrict updates or Restrict creations for normal feature-branch development.
- After the initial PR runs, require status check **script-contract** (select the exact check shown on the PR, GitHub Actions source); require branches up to date.
- If solo and authoring PRs under your own account, 1 approval will block merging until a distinct eligible reviewer is available. A bot comment is not automatically an eligible approval. 0 approvals is a temporary PR-only alternative, not enforced independent review; it requires explicit Owner decision.
- Do not merge the bootstrap PR until checks and review have passed. No bypass, no direct push.

Official reference: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets
