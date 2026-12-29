# 上游来源与许可证记录

> 同步日期：2026-12-29。按决策 D6，本仓库直接拷入上游文件、不保留上游 git 历史；需要时按以下 URL 与 commit SHA 手动 diff。

## 1. Typora claude-like

| 项 | 记录 |
|---|---|
| 上游仓库 | [Muyiiiii/Typora_Claude-Like_Theme](https://github.com/Muyiiiii/Typora_Claude-Like_Theme) |
| 同步 commit | `f048db7ad1678afabc10e988620f2d74e8846d05`（2026-07-02，`Update README with Chinese theme description`） |
| 许可证 | MIT，Copyright (c) 2026 Muyiiiii，归档于 [LICENSES/typora-claude-like-MIT.txt](LICENSES/typora-claude-like-MIT.txt) |
| 本地目录 | `typora/claude-like/` |
| 同步日期 | 2026-12-29 |

本地相对上游的差异（仅 CSS，其余 README / LICENSE / try.md / image 与同步 commit 一致）：

- 三个 CSS 文件顶部新增 3 组 `@font-face`，从 `./claude-like/fonts/` 相对路径加载 `AnthropicSerifWebText.ttf`、`AnthropicSansWebText.ttf`、`AnthropicMonoWeb.ttf`。
- `--font-body` / `--font-ui` / `--font-mono` 分别把 `"Anthropic Serif Web"` / `"Anthropic Sans Web"` / `"Anthropic Mono Web"` 放到首位；上游 head 已不再内置这些字体。
- 字体统一到顶层 `fonts/anthropic/` 后，`typora/claude-like/claude-like/fonts/` 作为过渡期副本保留，供整目录手动复制；`scripts/install-typora.sh` 从顶层 `fonts/` 拷贝。

## 2. Obsidian claude-minimal

| 项 | 记录 |
|---|---|
| 上游仓库 | [zihaveaDream/obsidian-claude-minimal](https://github.com/zihaveaDream/obsidian-claude-minimal) |
| 同步 commit | `c64020c87610cebf3188febbfd7156a3c51b9687`（2026-05-19，`feat: update readme`） |
| 许可证 | **无 LICENSE 文件**，默认保留所有权利；说明见 [LICENSES/obsidian-claude-minimal-NOTICE.md](LICENSES/obsidian-claude-minimal-NOTICE.md) |
| 本地目录 | `obsidian/claude-minimal/` |
| 同步日期 | 2026-12-29 |

迁入范围与改动：

- 迁入 `Claude for Minimal.css`（与上游逐字节一致）、`assets/` 3 张截图；未迁入 `Claude Minimal/` 主题包装版与 `.DS_Store`（D7）。
- README 迁移自上游，字体目录改为 `../../fonts/...`，更新文件名与安装说明，并删除已不存在的主题包装版章节。
- 字体不随主题目录分发，由 `scripts/install-obsidian.sh` 安装到系统字体目录。

## 3. 字体来源

| 顶层文件 | 来源 | 用途 | 授权 |
|---|---|---|---|
| `fonts/anthropic/AnthropicSerifWebText.ttf` | 由原 `typora/claude-like/claude-like/fonts/` 迁入；与 Obsidian 上游同名文件 MD5 一致 | Typora、Obsidian | Anthropic 版权，见字体声明 |
| `fonts/anthropic/AnthropicSansWebText.ttf` | 同上 | Typora（Obsidian 可选用） | 同上 |
| `fonts/anthropic/AnthropicMonoWeb.ttf` | 原 Typora 主题副本；与 Obsidian 的 Mono 字体不是同一文件 | Typora | 同上 |
| `fonts/anthropic/AnthropicMonoVariable.ttf` | Obsidian 上游 `fonts/anthropic/AnthropicMonoVariable-Regular.ttf`（重命名） | Obsidian | 同上 |
| `fonts/noto-serif-sc/*.ttf`（9 字重 + 可变字体） | Obsidian 上游 `fonts/noto-serif-sc/` | Obsidian | SIL OFL 1.1，见 [LICENSES/noto-serif-sc-OFL.txt](LICENSES/noto-serif-sc-OFL.txt) |

字体授权与风险说明见 [LICENSES/fonts-anthropic-NOTICE.md](LICENSES/fonts-anthropic-NOTICE.md)。
