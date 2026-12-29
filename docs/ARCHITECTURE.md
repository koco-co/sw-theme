# sw-theme 项目架构设计方案

> 目标：把 `obsidian-claude-minimal` 整合进本仓库，与已迁入的 `Typora_Claude-Like_Theme` 并存。
> 状态：已落地（2026-12-29 完成迁移、脚本与文档，并已本地验证安装脚本）。

## 1. 现状调研

| 项 | Typora claude-like（已迁入） | obsidian-claude-minimal（待迁入） |
|---|---|---|
| 上游 | Muyiiiii/Typora_Claude-Like_Theme | zihaveaDream/obsidian-claude-minimal @ `c64020c` |
| 许可证 | MIT（Muyiiiii） | **上游无 LICENSE 文件**（需联系作者或在 UPSTREAM.md 标注） |
| 核心文件 | `claude-like{,-grey,-dark}.css` | `Claude for Minimal.css`（snippet）、`Claude Minimal/`（包装主题，与 snippet 几乎相同，差一行 `@import`） |
| 字体加载 | CSS 内 `@font-face` + 相对路径 `./claude-like/fonts/` | **无 `@font-face`**，依赖用户把字体安装到系统 |
| Anthropic 字体 | Serif / Sans / Mono Web | Serif / Sans（与 Typora 的 **md5 完全一致**）；Mono 为 `MonoVariable`（**与 Typora 的 MonoWeb 不同**） |
| Noto Serif SC | 无 | 9 个字重 + 可变字体，约 137MB |
| 体积 | ~832KB | ~220MB（主要是字体） |

关键结论：
1. 两个项目的 Serif、Sans 字体文件完全相同，可去重；Mono 是两个不同文件，不能合并。
2. Typora 是 `@font-face` 相对路径加载，Obsidian 是系统字体加载，字体“分发机制”不同，不能共用同一套引用方式。
3. 两套 CSS 的选择器体系完全不同（Typora `#write`，Obsidian `.markdown-source-view` 等），不具备合并为单一样式表的可能。

## 2. 已确认的设计决策

| # | 决策 | 结论 |
|---|---|---|
| D1 | 字体位置 | 放入顶层 `fonts/`，单一事实来源 |
| D2 | Noto Serif SC | 全部 9 字重 + 可变字体入库（OFL 许可，可再分发） |
| D3 | 字体分发 | 源码在顶层 `fonts/`，由 `scripts/install-*.sh` 拷贝到各软件目标目录 |
| D4 | 目录维度 | 按“软件/主题”两级：`typora/claude-like/`、`obsidian/claude-minimal/` |
| D5 | Design tokens | 不抽取，两套 CSS 独立维护，色板在文档中对照记录 |
| D6 | 上游同步 | 直接拷入文件，不保留上游 git 历史；`UPSTREAM.md` 记录 URL + commit SHA + 许可证 |
| D7 | Obsidian 包装主题 | 只保留 snippet，`Claude Minimal/` 不入库 |

## 3. 目标目录结构

```text
sw-theme/
├── README.md                     # 总览：主题矩阵 + 各软件安装入口
├── UPSTREAM.md                   # 上游来源、commit SHA、许可证、同步日期
├── LICENSES/                     # 各第三方许可证归档（MIT、OFL、Anthropic 字体声明等）
├── docs/
│   ├── ARCHITECTURE.md           # 本文档
│   └── palette.md                # 两端色板 / 字体栈对照表（D5）
├── fonts/                        # 字体唯一来源（D1）
│   ├── anthropic/
│   │   ├── AnthropicSerifWebText.ttf
│   │   ├── AnthropicSansWebText.ttf
│   │   ├── AnthropicMonoWeb.ttf          # Typora 使用
│   │   └── AnthropicMonoVariable.ttf     # Obsidian 使用
│   └── noto-serif-sc/            # Obsidian 使用，9 字重 + Variable（D2）
├── scripts/
│   ├── install-typora.sh         # 拷主题 css + 字体到 Typora themes 目录
│   ├── install-obsidian.sh       # 拷 snippet 到 vault/.obsidian/snippets，并提示/安装系统字体
│   └── lib/common.sh             # 路径探测、字体拷贝等公共函数
├── typora/
│   └── claude-like/              # 保持现有结构，不改 CSS
│       ├── claude-like*.css
│       ├── README.md  LICENSE  try.md  image/
│       └── claude-like/fonts/    # 见 §4：由脚本生成，不再提交
└── obsidian/
    └── claude-minimal/
        ├── Claude for Minimal.css
        ├── README.md             # 迁移自上游，字体路径指向顶层 fonts/
        └── assets/               # 效果截图
```

## 4. 字体处理细则

- **Typora**：CSS 内 `url("./claude-like/fonts/xxx.ttf")` 不改。`install-typora.sh` 将 `fonts/anthropic/` 中的 Serif/Sans/MonoWeb 拷到目标 Typora 主题目录的 `claude-like/fonts/`。
  - 过渡期：仓库内现有 `typora/claude-like/claude-like/fonts/` 暂时保留以兼容“整目录手动复制”的用法；待脚本稳定后再决定是否删除（避免与顶层重复）。
- **Obsidian**：不使用 `@font-face`，字体需安装到系统。`install-obsidian.sh` 在 macOS 复制到 `~/Library/Fonts/`，Linux 复制到 `~/.local/share/fonts/`，Windows 在 README 里提示手动安装。
- **去重**：Serif/Sans 仅一份；Mono 两份不同文件，**以不同文件名并存**，不覆盖。
- **体积**：仓库首次迁入后约 +140MB，需在 README 注明；后续若超限再考虑 Git LFS 或 Release 附件（作为备选，不在本次范围）。

## 5. 迁移步骤（已完成）

1. 创建 `obsidian/claude-minimal/`，迁入 `Claude for Minimal.css`、`README.md`、`assets/`（不含 `Claude Minimal/` 与 `.DS_Store`）。
2. 创建顶层 `fonts/`，迁入 Anthropic（4 个文件）与 Noto Serif SC。
3. 重写 `obsidian/claude-minimal/README.md` 中字体路径为 `../../fonts/...`。
4. 编写 `scripts/` 三个脚本，并在两台环境（macOS 为主）验证安装。
5. 新建 `UPSTREAM.md`、`LICENSES/`、`docs/palette.md`；更新根 `README.md`（主题矩阵 + 目录树）。
6. 原子化提交：`feat(obsidian): ...`、`chore(fonts): ...`、`feat(scripts): ...`、`docs: ...`。

## 6. 风险与待办

| 风险 | 说明 | 应对 |
|---|---|---|
| Obsidian 上游缺 LICENSE | 默认保留所有权利，再分发有法律风险 | 迁入前向作者提 issue 请求补许可证；在 `UPSTREAM.md` 注明 |
| Anthropic 字体授权 | 上游 README 自己也提示授权不明；Typora 项目已再分发 | 在 `LICENSES/` 注明版权属 Anthropic，仓库仅个人使用；若公开发布需重新评估 |
| 仓库体积 | +140MB，`git clone` 变慢 | 已接受（D2）；可后续按需上 LFS |
| Mono 字体不一致 | 两端使用不同文件 | 并存，文件名区分 |
| 与上游脱节 | 不保留历史（D6），无法 merge | 通过 `UPSTREAM.md` 记录 SHA，需要时手动 diff |

## 7. 扩展约定

- 新增软件主题：`<software>/<theme-name>/`，需含 `README.md` 与许可证；公共字体放 `fonts/`，安装逻辑加 `scripts/install-<software>.sh`。
- 每个主题目录自包含 CSS 与说明，不跨目录引用其他主题的 CSS。
