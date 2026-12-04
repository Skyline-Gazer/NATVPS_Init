# Contributing

- dev 是开发分支。所有改动先提交到 dev；隔离工作可从 dev 创建短期分支，再合入 dev。
- main 仅接受同仓库 dev → main PR。禁止直接推送 main、绕过审核、自动合并或强推。使用 merge commit 保留长期分支的共同历史，不删除 dev。
- 每个脚本需配套同目录的 `<stem>.md`；更新索引和实际验证证据。遵循 [文档规范](docs/CONVENTIONS.md) 和 [AGENTS.md](AGENTS.md) 的术语、写作约束。
- 运行 `python3 .github/tools/validate.py`（PyYAML 6.0.2）和适用的语法、静态或隔离测试。
- 发布 PR 必须通过 script-docs、release-source、compatibility-tests 和所有已启用的 review bot 检查（至少 CodeRabbit、Sourcery；已启用 Devin Review 时也包括它）。逐条修复 PR 评论并提交回归证据，原 reviewer 复审最新提交并确认解决，误报须有证据和 reviewer 确认。CodeRabbit 必须实际批准；其他 bot 不要求其不支持的 GitHub Approval，但必须完成审核并确认其问题已解决。所有 threads 必须解决；跳过、限流、未运行或未确认均阻塞合并。
- Owner 明确授权后才能合并。详见 [Ruleset 配置](docs/RULESET.md)。
