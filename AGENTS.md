# Agent instructions

这是个人脚本收藏库，不是运行平台。优先复用已有脚本，保持独立和最少依赖。

1. 从 [docs/INDEX.md](docs/INDEX.md) 定位脚本，读取其同目录的 `<stem>-storytell.md`，再读取源码。
2. 新脚本按用途放入 scripts/<category>/（复杂脚本可用子目录）；按 [docs/CONVENTIONS.md](docs/CONVENTIONS.md) 和 [模板](templates/SCRIPT-storytell.md) 添加逐脚本文档，更新索引。每个可执行脚本独立配对。
3. 参数、交互、无终端、静默、依赖、权限、副作用及验证证据必须与源码一致。未知版本明确标为 unverified；不得虚构测试。
4. 不自动执行高风险脚本，不访问真实凭据，不在未获授权的机器上安装、更新、删除或重启。测试使用隔离环境；不得提交秘密或敏感输出。
5. 所有改动使用 topic branch + PR；禁止直接推送 main、强推 main、自动合并及绕过审核。review comments 经实际修复或说明后由审查方确认。Owner 批准前不合并。
6. 运行文档校验和适用语法/静态检查。不要为简单脚本引入通用框架或重复文档。
