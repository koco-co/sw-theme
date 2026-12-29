# 色板与字体栈对照

> 按决策 D5，两套主题的 CSS 独立维护，不抽取共享 design tokens；本文仅做对照记录。数值直接取自各自 CSS：Typora 为 `typora/claude-like/claude-like{,-grey,-dark}.css` 的 `:root`，Obsidian 为 `obsidian/claude-minimal/Claude for Minimal.css` 的 `body` / `body.theme-light` / `body.theme-dark`。修改主题时以 CSS 为准，并同步更新本表。

## 1. 色板对照

| 语义 | Typora 变量 | Typora Light | Typora Grey | Typora Dark | Obsidian 变量 | Obsidian Light | Obsidian Dark |
|---|---|---|---|---|---|---|---|
| 主背景 | `--bg-color` | `#faf9f5` | `#444a52` | `#151210` | `--claude-bg` | `#faf9f5` | `#262624` |
| 次级 / 侧栏背景 | `--side-bar-bg-color` | `#f5f2ec` | `#3d434a` | `#171411` | `--claude-bg-alt` | `#f5f4ed` | `#30302e` |
| 窗口 / 抬升背景 | `--window-bg-color` | `#f6f3ed` | `#474d55` | `#181512` | `--claude-bg-raised` | `#ffffffcc` | `rgba(48, 48, 46, 0.80)` |
| 悬停背景 | `--item-hover-bg-color` | `rgba(194, 113, 62, 0.08)` | `rgba(200, 148, 120, 0.14)` | `rgba(213, 149, 103, 0.1)` | `--claude-bg-hover` | `#f0eee6` | `#141413` |
| 正文文字 | `--text-color` | `#2b2621` | `#dde2e7` | `#ddd4ca` | `--claude-text` | `#141413` | `#faf9f5` |
| 标题文字 | `--heading-color` | `#1c1815` | `#ecf0f5` | `#f2e9df` | 未单独定义，沿用 `--claude-text` | `#141413` | `#faf9f5` |
| 次要 / 控件文字 | `--control-text-color` | `#72695e` | `#9aa3ac` | `#a7998b` | `--claude-muted` | `#3d3d3a` | `#c2c0b6` |
| 弱化文字 | `--code-muted-color`（代码注释/弱化） | `#6f665d` | `#8c95a0` | `#9f8f81` | `--claude-faint` | `#73726c` | `#9a9c92` |
| 强调色 | `--accent-color` | `#bc6a3a` | `#c89478` | `#d59567` | `--claude-accent` | `#d97757` | `#d97757` |
| 强调色悬停 | — | — | — | — | `--claude-accent-hover` | `#bf6243` | `#bf6243` |
| 强调色柔和底 | — | — | — | — | `--claude-accent-soft` | `rgba(217, 119, 87, 0.14)` | `rgba(217, 119, 87, 0.14)` |
| 普通边框 | `--border-color` | `#ddd5ca` | `#535a63` | `#2f2924` | `--claude-border` | `rgba(31, 30, 29, 0.15)` | `rgba(222, 220, 209, 0.15)` |
| 强边框（表头等） | `--table-border-strong-color` | `#cbb9a6` | `#6c7480` | `#5a4c41` | `--claude-border-strong` | `rgba(31, 30, 29, 0.30)` | `rgba(222, 220, 209, 0.30)` |
| 选中文本 | `--select-text-bg-color` | `#e8ddd0` | `#5b6470` | `#5a4234` | `--claude-selection` | `rgba(142, 164, 255, 0.30)` | `rgba(142, 164, 255, 0.34)` |
| 代码块背景 | `--code-bg-color` | `#fcfcfa` | `#4b525a` | `#1d1917` | `--claude-code-bg` | `rgba(61, 61, 58, 0.06)` | `rgba(194, 192, 182, 0.06)` |
| 代码块文字 | `--code-text-color` | `#1c1815` | `#e2e7ec` | `#e8dfd5` | 未单独定义，沿用 `--claude-text` | `#141413` | `#faf9f5` |
| 行内代码文字 | `--inline-code-color` | `#b14a40` | `#e6b09b` | `#e1a092` | `--claude-code-text` | `#8a2424` | `#f4a9a9` |
| 行内代码背景 | `--inline-code-bg-color` | `#f2eeea` | `#4f565f` | `#241d19` | `--claude-code-bg`（与代码块共用） | `rgba(61, 61, 58, 0.06)` | `rgba(194, 192, 182, 0.06)` |
| 行内代码边框 | `--inline-code-border-color` | `#d7cec5` | `#636b75` | `#3a3029` | `--claude-code-border` | `rgba(31, 30, 29, 0.15)` | `rgba(222, 220, 209, 0.15)` |
| 引用文字 | `--quote-text-color` | `#625950` | `#c4cad1` | `#d0c2b4` | `--blockquote-color` → `--claude-muted` | `#3d3d3a` | `#c2c0b6` |
| 引用边框 | `--quote-border-color` | `#d8cbbb` | `#6a7178` | `#4c4037` | `--claude-quote-border` | `rgba(31, 30, 29, 0.10)` | `rgba(222, 220, 209, 0.15)` |
| 引用背景 | `--quote-bg-color` | `#f3ede5` | `#424850` | `#1c1815` | 未单独定义 | — | — |
| 表格隔行背景 | `--table-alt-color` | `#f8f3ec` | `#474d55` | `#1a1613` | 未单独定义 | — | — |
| 表格行边框 | `--table-row-border-color` | `rgba(114, 105, 94, 0.26)` | `rgba(220, 226, 232, 0.14)` | `rgba(232, 223, 213, 0.14)` | 未单独定义 | — | — |
| 表格行悬停 | `--table-hover-color` | `rgba(188, 106, 58, 0.05)` | `rgba(200, 148, 120, 0.07)` | `rgba(213, 149, 103, 0.06)` | 未单独定义 | — | — |

### 1.1 Typora 代码高亮

| 变量 | Light | Grey | Dark |
|---|---|---|---|
| `--code-keyword-color` | `#7b2ff7` | `#b0a8d0` | `#b899ff` |
| `--code-string-color` | `#2f8f2f` | `#a0c0a8` | `#81cb82` |
| `--code-number-color` | `#c06a2a` | `#d6b48c` | `#d9a56f` |
| `--code-symbol-color` | `#2c5ec6` | `#95aacb` | `#89b1ea` |

### 1.2 Obsidian 补充 token

| 变量 | Light | Dark |
|---|---|---|
| `--text-accent` | `#a94f2d` | `#d97757` |
| `--text-accent-hover` | `#d97757` | `#e08a6e` |
| `--link-color` / `--link-external-color` | `#8a3f27` | `#e08a6e` |
| `--link-color-hover` | `#d97757` | `#f0a58a` |
| `--text-highlight-bg` | `rgba(217, 119, 87, 0.18)` | `rgba(217, 119, 87, 0.22)` |
| `--text-highlight-bg-active` | `rgba(217, 119, 87, 0.28)` | `rgba(217, 119, 87, 0.32)` |
| `--claude-quote-border-width` | `6px` | `6px` |
| 圆角 `--claude-radius-xs/sm/md/lg` | `6px / 8px / 12px / 16px` | 同左 |
| 过渡 `--claude-transition` | `160ms ease` | 同左 |
| 标题数字 | `--claude-heading-numeric-variant: oldstyle-nums proportional-nums`；`--claude-heading-font-features: "onum" 1, "lnum" 0` | 同左 |

## 2. 字体栈对照

| 用途 | Typora | Obsidian |
|---|---|---|
| 正文 | `--font-body`: `"Anthropic Serif Web", "Anthropic Serif", Georgia, "Times New Roman", "Songti SC", "Noto Serif CJK SC", "Source Han Serif SC", "PingFang SC", "Hiragino Sans GB", serif` | `--claude-font-text`: `"Anthropic Serif Web Text", Georgia, "Times New Roman", "Noto Serif SC", serif` |
| 界面 | `--font-ui`: `"Anthropic Sans Web", "PingFang SC", "Hiragino Sans GB", "Noto Sans CJK SC", "Source Han Sans SC", "Microsoft YaHei", "Segoe UI", sans-serif` | 默认同 `--claude-font-text`；可在 Obsidian Interface font 改用 `Anthropic Sans Web Text, system-ui, Noto Serif SC` |
| 等宽 / 代码 | `--font-mono`: `"Anthropic Mono Web", Menlo, Monaco, "SF Mono", Consolas, "Sarasa Mono SC", "Cascadia Code", monospace` | `--claude-font-mono` / `--claude-font-code`: `"Anthropic Mono Variable", "Noto Serif SC", ui-monospace, SFMono-Regular, Menlo, Consolas, monospace` |

差异要点：

- Typora 用 CSS `@font-face` 以相对路径 `./claude-like/fonts/` 加载字体，字体族名是 `Anthropic Serif Web` / `Anthropic Sans Web` / `Anthropic Mono Web`，中文回退以苹方 / 宋体等系统字体为主。
- Obsidian 不使用 `@font-face`，依赖系统安装后的真实字体族名 `Anthropic Serif Web Text` / `Anthropic Sans Web Text` / `Anthropic Mono Variable` / `Noto Serif SC`，中文回退显式使用 `Noto Serif SC`。
- 两端字体源码统一放在顶层 `fonts/`，由 `scripts/install-typora.sh` / `scripts/install-obsidian.sh` 分发。

## 3. 字体文件与使用关系

| 顶层源文件 | 字体族 | Typora | Obsidian | 说明 |
|---|---|---|---|---|
| `fonts/anthropic/AnthropicSerifWebText.ttf` | Anthropic Serif Web Text（Typora 内别名 Anthropic Serif Web） | 使用 | 使用 | 两端为同一文件 |
| `fonts/anthropic/AnthropicSansWebText.ttf` | Anthropic Sans Web Text（Typora 内别名 Anthropic Sans Web） | 使用 | 可选 | 两端为同一文件 |
| `fonts/anthropic/AnthropicMonoWeb.ttf` | Anthropic Mono Web | 使用 | 不使用 | 与 MonoVariable 不是同一文件 |
| `fonts/anthropic/AnthropicMonoVariable.ttf` | Anthropic Mono Variable | 不使用 | 使用 | 来自 Obsidian 上游 |
| `fonts/noto-serif-sc/NotoSerifSC-*.ttf`（9 字重 + 可变字体） | Noto Serif SC | 不使用 | 使用 | SIL OFL 1.1 |
