# Contributing

- 先查看索引，避免重复脚本。脚本、配套 storytell、索引和测试证据应在同一个 PR 内更新。
- 从 main 创建 topic branch；使用小粒度提交。所有变化（包括纯文档和 CI）走 PR，不能直接 push main。
- 提交前执行 `python3 .github/tools/validate.py`（需要 PyYAML 6.0.2）及适用的语法、静态或隔离测试。
- Review 必须核对源码与参数、静默/交互能力、依赖、权限、副作用、真实测试记录；不得仅凭 CI 通过认定实机已验证。
- 修复审核反馈并重新审核；Owner 明确批准后才可合并。CI 与审核不可跳过。
- 仓库管理员按 [Ruleset 配置](docs/RULESET.md) 启用保护。独立审批者不可与 PR 作者相同；自动评论不一定是有效 GitHub Approval。
