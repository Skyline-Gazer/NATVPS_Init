# Agent instructions

本仓库存放独立脚本及其使用文档。不引入统一运行框架、MCP 或服务。

## Documentation

- 从 [docs/INDEX.md](docs/INDEX.md) 查找脚本，读取同目录的 `<stem>.md` 和源码。
- 新增、修改脚本时，按 [docs/CONVENTIONS.md](docs/CONVENTIONS.md) 和 [templates/SCRIPT.md](templates/SCRIPT.md) 更新配套文档及索引。每个脚本必须有独立文档，含 YAML front matter。
- 参数、终端要求、交互、静默模式、依赖及版本、权限、副作用、测试记录必须与源码和证据一致。未知值标记为 unverified，不得虚构结果。
- 使用隔离环境测试；未经授权，不得在真实环境安装、更新、删除、重启服务或访问凭据。

## Terminology and writing

以下要求适用于代码注释、文档、文件名、Issue、PR、commit message、review 回复和 Agent 报告：
- 使用软件开发行业通用术语及官方产品名称，如 script documentation、YAML front matter、CLI arguments、dependencies、non-interactive mode、code review、CI、pull request。
- 禁止自造术语、非行业通用黑话、未经定义的缩写、营销措辞和无实际含义的修饰语。不得为常规概念另造名称或品牌。
- 表达准确、清晰、简洁（precise, clear, concise）。直接说明对象、行为、条件、结果与限制；避免堆叠形容词、重复结论及空泛总结。
- 专有术语必须必要、准确并与官方文档或代码一致；确需引入项目特有概念时，先定义含义并说明必要性。不要将本仓库约定称为行业标准。
- 区分事实、推断、计划和已验证结果。提供可复现的命令、路径、版本或证据；无证据不得声称通过或完成验证。

## Git and review

- dev 是默认开发分支。所有变更先提交到 dev；需要隔离时从 dev 创建短期分支并先合入 dev。
- main 只接受同仓库 dev → main 的 PR；禁止直接 push main、强推、绕过检查或自动合并。不要从 main 创建开发分支。
- PR 必须通过 CI 及独立 code review bot 审核。修复有效问题并让 bot 重新审核最新提交；不能自行标记未经确认的问题为已解决，不能要求 bot 无条件批准。
- 未获得实际 bot approval、检查失败、审核被跳过或限流、有未解决 review thread 时不得合并。Owner 明确授权前不合并。
- 合并 dev → main 使用 merge commit，保留分支历史；不删除 dev。
