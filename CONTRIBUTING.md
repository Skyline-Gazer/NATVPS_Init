# Contributing

- dev 是开发分支。所有改动先提交到 dev；隔离工作可从 dev 创建短期分支，再合入 dev。
- main 仅接受同仓库 dev → main PR。禁止直接推送 main、绕过审核、自动合并或强推。使用 merge commit 保留长期分支的共同历史，不删除 dev。
- 每个脚本需配套同目录的 `<stem>.md`；更新索引和实际验证证据。遵循 [文档规范](docs/CONVENTIONS.md) 和 [AGENTS.md](AGENTS.md) 的术语、写作约束。
- 运行 `python3 .github/tools/validate.py`（PyYAML 6.0.2）和适用的语法、静态或隔离测试。
- 发布 PR 必须通过 script-docs、release-source 和 CodeRabbit 检查；CodeRabbit 必须对最新提交实际提交批准。修复有效反馈并等待重新审核，不得用跳过、限流、无条件批准或手动关闭未确认的问题代替审核。
- Owner 明确授权后才能合并。详见 [Ruleset 配置](docs/RULESET.md)。
