# sw-theme Design Specification

> 本文件是 `sw-theme` 仓库的唯一公共设计规范（Single Source of Truth）。  
> 视觉基准：Claude.ai 文档预览（渲染态 + 源码态）。  
> 所有客户端主题（Typora、Obsidian 及后续新增平台）在配色、字体、排版节奏、Markdown 组件、源码视图与外部 UI 上均应以本文档为准。

---

## 1. 设计原则

1. **文档优先，界面退后（Editorial Quietness）**
   - 浅色模式以纯白画布与极浅中性灰层级为主，不引入暖米白底色或高饱和品牌强调色，避免 UI 与内容争抢注意力。
2. **内外语义分离（Serif Prose vs. Sans Chrome）**
   - **文档内部**（正文、标题、表格、引用）：使用偏纤细的衬线体（西文衬线 + 中文宋体），呈现出版物级阅读质感。
   - **文档外部**（侧边栏、标签页、面包屑、工具栏、弹窗、菜单、状态栏）：使用干净的无衬线体（西文无衬线 + 系统黑体），保证小字号下的高可扫读性。
   - **代码语境**（行内代码、代码块、行号槽、Markdown 代码围栏）：使用等宽字体，中文回退衬线宋体以保持与上下文基线和谐。
3. **克制的层级（Hairline & Subtle Weight）**
   - 优先通过字号微调、半粗字重（`500`–`600`）、细灰分割线（`1px`）与留白建立秩序，避免粗重字重（`700`+）、厚边框、斑马纹和重阴影。
4. **结构一致，色板可换（Token-Driven Variants）**
   - 浅色（Light）、灰蓝（Grey）、深色（Dark）三类主题共享同一套布局、字号、字重、圆角、间距和组件规则，仅通过变量层切换色彩语义。

---

## 2. 字体系统（Typography）

### 2.1 字体栈

| 语义角色 | CSS Token（Typora / Obsidian） | 字体栈（按优先级） | 用途 |
| --- | --- | --- | --- |
| 正文与标题 | `--font-body` / `--claude-font-text` | `"Anthropic Serif Web", "Songti SC", "Noto Serif SC", "Noto Serif CJK SC", "Source Han Serif SC", Georgia, "Times New Roman", serif` | 文档正文、H1–H6、表格、引用、源码态正文 |
| 外部 UI | `--font-ui` / `--claude-font-interface` | `"Anthropic Sans Web", "PingFang SC", "Hiragino Sans GB", "Noto Sans CJK SC", "Source Han Sans SC", "Microsoft YaHei", -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif` | 侧边栏、标签页、顶栏/面包屑、按钮、弹窗、菜单、状态栏、代码块语言标签、Properties 标题与键名 |
| 等宽代码 | `--font-mono` / `--claude-font-code` | `"Anthropic Mono Web", "Anthropic Mono Variable", Menlo, Monaco, "SF Mono", Consolas, "Songti SC", "Noto Serif SC", monospace` | 行内代码、代码块、源码态围栏与行号槽、Frontmatter / Properties 值 |

> **约束**：
> - 中文正文优先 `Songti SC`（macOS 预装，笔画偏纤细，最接近基准效果），以 `Noto Serif SC` 兜底（由安装脚本分发），保证跨平台可用性。
> - Obsidian snippet 直接声明并强制应用以上字体栈，确保任意 Vault 开箱即用；**禁止**将侧边栏、标签页、面包屑等外部 UI 误指向标题/正文字体。
> - 代码内中文回退 `"Songti SC", "Noto Serif SC"`，保证 `"报告.pdf"`、`` `入.pdf 出.pdf` `` 等中英混排视觉协调。

### 2.2 字号、字重与行高层级

基准正文字号：Typora `15.5px`（`html`），Obsidian 跟随默认 `15px`（`baseFontSize`）。

| 元素 | 字号 | 字重 | 行高 | 上间距 | 下间距 | 其他 |
| --- | --- | --- | --- | --- | --- | --- |
| 正文（Body / `p`） | `1em` | `400` | `1.68` | `0.72em` | `0.72em` | `letter-spacing: 0` |
| H1 / 文档内标题 | `1.52em` | `600` | `1.28` | `0.4rem`–`1.35em` | `0.6em`–`0.65em` | 禁止 `oldstyle-nums` |
| H2 | `1.24em` | `600` | `1.34` | `1.55em`–`1.6em` | `0.55em` | 等高数字 |
| H3 | `1.12em` | `600` | `1.38` | `1.35em` | `0.45em` | 等高数字 |
| H4 | `1.04em` | `600` | `1.42` | `1.2em`–`1.5em` | `0.4em`–`0.55em` | 等高数字 |
| H5 | `1em` | `600` | `1.45` | `1.5em` | `0.55em` | 禁用 `small-caps` |
| H6 | `0.96em` | `600` | `1.45` | `1.5em` | `0.55em` | 次要灰文字，禁用 `small-caps` |
| 加粗（`strong` / `b`） | 继承 | `600` | 继承 | — | — | 使用标题主色（`#141413`） |
| 表格（`th` / `td`） | `0.94em` | `500` / `400` | `1.5` / `1.58` | — | — | 衬线体，等高数字 |
| 行内代码（Inline Code） | `0.875em` | `400` | 继承 | — | — | 不加粗、不染红 |
| 代码块（Code Block） | `0.875em` | `400` | `1.62` | `1rem` | `1.2rem` | — |
| 代码块语言标签 | `0.75rem` | `400` | `1.2` | — | — | 无衬线 UI 字体 |
| 源码态正文 | `0.94rem`–`0.96em` | `400` | `1.65` | — | — | 行号槽 `0.8em` |

**数字排版约束**：正文、标题、表格统一使用 `font-variant-numeric: lining-nums tabular-nums;`（`font-feature-settings: "lnum" 1, "onum" 0;`），严禁开启 `oldstyle-nums`。

---

## 3. 色彩系统（Color Palette）

### 3.1 浅色模式（Light — 基准方案）

| 语义 | 色值 | 说明 / 用途 |
| --- | --- | --- |
| 画布主背景 | `#ffffff` | 文档编辑区、阅读区、侧边栏主背景 |
| 窗口 / 顶栏底色 | `#fafafa` | 标签栏、窗口顶栏、功能栏（Ribbon）、引用/Properties 极浅背景 |
| 标题主色 / 强文字 | `#141413` | H1–H6、加粗文本、选中导航文字、表头、链接主色 |
| 正文主色 | `#1f1f1f` | 正文、表格内容、行内代码与代码块普通文本 |
| 次要文字 | `#525252`（Obsidian）/ `#6b6b6b`（Typora） | 引用文字、图标、次级控件、H6 |
| 弱化文字 | `#8c8c8c` | 源码标记、辅助说明、Properties 标题 |
| 代码语言标签 | `#737373` | 代码块左上角语言提示（如 `bash`） |
| 细边框 / 分割线 | `#e5e5e5` | 侧栏分割线、代码块边框、表格水平线、Properties 边框、顶栏底线 |
| 强边框 | `#d4d4d4` | 引用左竖条、控件焦点边框、悬停态强调边框 |
| 悬停底色 | `#f4f4f4` | 列表项、按钮、导航项悬停 |
| 导航选中底色 | `#ededed` | 侧边栏当前文件圆角条背景（无橙色边框/左竖条） |
| 源码当前行高亮 | `#f2f2f2` | 源码视图激活行整行浅灰底色 |
| 行内代码底色 | `#f2f2f2` | 行内代码芯片背景（无边框） |
| 中性强调色 | `#404040` | 复选框、焦点态、偏好设置高亮（禁用橙红） |
| 文本选区 | `rgba(0, 0, 0, 0.10)` | 克制的中性灰选区 |
| 链接下划线 | `rgba(0, 0, 0, 0.30)` | 悬停时过渡为 `currentColor` |
| 表格行悬停 | `rgba(0, 0, 0, 0.02)` | 极轻微悬停提示 |

### 3.2 灰蓝与深色变体（Grey / Dark）

变体主题**保留各自底色氛围**，但同步遵循中性化强调色（无橙红）与一致的结构规范。

| 语义 | Typora Grey | Typora Dark | Obsidian Dark |
| --- | --- | --- | --- |
| 画布主背景 | `#444a52` | `#151210` | `#262624` |
| 侧边栏背景 | `#3d434a` | `#171411` | `#262624` |
| 窗口 / 顶栏底色 | `#474d55` | `#181512` | `#20201e` |
| 标题主色 | `#ecf0f5` | `#f2e9df` | `#faf9f5` |
| 正文主色 | `#dde2e7` | `#ddd4ca` | `#ebe9e4` |
| 次要文字 | `#9aa3ac` | `#a7998b` | `#c2c0b6` |
| 细边框 / 分割线 | `#535a63` | `#2f2924` | `rgba(222, 220, 209, 0.14)` |
| 中性强调色 | `#cbd5e1` | `#d6d3ce` | `#d4d4ce` |
| 导航选中底色 | `rgba(255, 255, 255, 0.12)` | `rgba(255, 255, 255, 0.11)` | `rgba(255, 255, 255, 0.11)` |
| 行内代码底色 | `rgba(255, 255, 255, 0.10)` | `rgba(255, 255, 255, 0.09)` | `rgba(255, 255, 255, 0.09)` |
| 代码块背景 | `#444a52` | `#151210` | `#20201e` |
| 代码块边框 | `#5d6670` | `#332b25` | `rgba(222, 220, 209, 0.14)` |
| 源码当前行高亮 | `rgba(255, 255, 255, 0.06)` | `rgba(255, 255, 255, 0.06)` | `rgba(255, 255, 255, 0.06)` |

### 3.3 语法高亮与源码标题色

| Token 类别 | 浅色模式 | 灰蓝 / 深色模式 | 说明 |
| --- | --- | --- | --- |
| 源码态标题（`#`–`######`） | `#7c3aed` | `#c4b5fd` | 仅在源码模式启用；预览/Live Preview 保持主标题色 |
| 源码行号槽 | `#9ca3af` | `#8c95a0` / `#7c7268` / `#7c7d75` | 弱化辅助色，等宽数字 |
| 注释 / Meta | `#6e7781` | `#9aa5b1` / `#9f8f81` / `#9a9c92` | — |
| 命令 / 关键字 / 内建 / 数字 / 标签 | `#0550ae` | `#93c5fd` | 如 `pip`、`python3` |
| 字符串 / 正则 / 字符 | `#116329` | `#86efac` | 如 `'markitdown[...]'`、`"报告.pdf"` |
| 变量 / 操作符 / 括号 / 普通代码 | `#1f1f1f` | 跟随 `--code-text-color` | 保持中性深/浅色 |

---

## 4. 间距、版心与圆角（Layout & Radii）

### 4.1 版心宽度（Typora `#write`）

| 视口 | 最大宽度 | 内边距 |
| --- | --- | --- |
| ≤ `768px` | `100%` | `24px 20px 84px` |
| 默认 | `760px` | `36px 32px 104px` |
| ≥ `1400px` | `800px` | `36px 32px 104px` |
| ≥ `1800px` | `840px` | `36px 32px 104px` |

### 4.2 圆角刻度

| 层级 | 圆角值 | 用途 |
| --- | --- | --- |
| `xs` | `5px` | 行内代码芯片、标签 Pill |
| `sm` | `7px` | 侧边栏选中项、标签页、输入框、按钮、Callout |
| `md` | `10px` | 代码块、Frontmatter / Properties 卡片、TOC、弹窗、Quick Open |
| `lg` | `12px` | 大型浮层或扩展卡片 |
| 引用块 | `0 8px 8px 0` | 右侧圆角，左侧与 `3px` 竖条齐平 |

### 4.3 动效与滚动条

- 交互过渡：`140ms ease`；在 `prefers-reduced-motion: reduce` 下收敛为 `1ms linear`。
- 滚动条：细条（`8px`），透明轨道，半透明中性灰滑块。

---

## 5. Markdown 组件规范

### 5.1 标题与强调

- 标题保持克制的字号梯度（H1 `1.52em` / H2 `1.24em` / H3 `1.12em`），字重统一 `600`。
- 加粗（`strong` / `b`）使用 `600` 半粗与标题主色，不使用 `700`+ 的厚重渲染。
- 链接保持中性主色，搭配细下划线（`1px`、`text-underline-offset: 0.2em`、`rgba(0, 0, 0, 0.30)`），悬停加深至 `currentColor`。

### 5.2 列表与引用

- 无序/有序列表左缩进 `1.5rem`，单项垂直间距 `0.28em`–`0.3em`，列表标记色与主标题一致。
- 嵌套列表垂直外边距收紧至 `0.25em 0`。
- 引用块（`blockquote`）：左侧 `3px` 中性灰竖条 + 极浅底色（浅色 `#fafafa`）+ 右侧 `8px` 圆角 + `0.55rem 1rem` 内边距，文字取次要灰。

### 5.3 行内代码（Inline Code）

- **禁止**使用红色/橙棕色文字，**禁止**使用药丸全圆角（`999px`）与重边框。
- 统一采用浅灰底色（`#f2f2f2`）+ 深炭色文字（`#1f1f1f`）+ `5px` 圆角 + `0.1em 0.36em` 内边距 + `0.875em` 字号。
- 仅在阅读态与 Live Preview 中显示背景芯片；**源码模式（非 Live Preview）**下保持无背景纯等宽文本。

### 5.4 代码块（Fenced Code Block）

- 容器：纯白底（浅色 `#ffffff`）+ `1px solid #e5e5e5` 细边框 + `10px` 圆角 + 无阴影，外边距 `1rem 0 1.2rem`。
- 内边距：`0.95rem 1.1rem`（Typora 带 `lang` 属性时 `padding-top: 2.05rem`，左上角 `top: 0.6rem; left: 1.1rem` 显示无衬线弱化语言标签）。
- 嵌套重置：代码块内的 `code` / `pre` 必须清零 `background`、`border`、`padding` 与 `margin`，防止叠加行内代码芯片样式或产生多余空行。
- Obsidian CM6 Live Preview 通过 `.HyperMD-codeblock` 逐行绘制 `border-inline`，仅在 `.HyperMD-codeblock-begin` / `.HyperMD-codeblock-end` 绘制上下边框与圆角，避免行间出现横线。

### 5.5 表格（Table）

- 宽度 `100%`，`border-collapse: collapse`，背景完全透明。
- **仅保留水平细分割线**：表头下方与每一行（含末行）下方绘制 `1px solid #e5e5e5`；**去掉**表头上方粗线、所有竖向边框与斑马纹。
- 表头 `th`：`font-weight: 500`、左对齐、底部对齐、`padding: 10px 18px 10px 0`。
- 单元格 `td`：`font-weight: 400`、左对齐、顶部对齐、`padding: 11px 18px 11px 0`；末列 `padding-right: 0`。

### 5.6 分割线与 Frontmatter / Properties

- `hr`：`1px` 实线，`#e5e5e5`，上下外边距 `26px`。
- Frontmatter（Typora `pre.md-meta-block`）与 Properties（Obsidian `.metadata-container`）：统一为与代码块语言一致的极简卡片——`#fafafa` 底色、`1px solid #e5e5e5` 边框、`10px` 圆角、无虚线、无噪点纹理、无毛玻璃、无阴影。

### 5.7 Callout（Obsidian）

- 使用极浅底色（`--claude-quote-bg`）+ 细灰外框（`--claude-border`）+ 左侧 `3px` 语义色条，标题采用无衬线 UI 字体 `600` 字重；语义色保持低饱和克制，不铺满渐变大底。

---

## 6. 源码视图规范（Source Code Mode）

适用于 Typora `#typora-source` 与 Obsidian `.markdown-source-view.mod-cm6:not(.is-live-preview)`：

- **背景与行号**：画布与主背景一致，左侧行号槽无竖向分割线，文字弱化为 `#9ca3af`（暗色同步弱化）。
- **激活行**：整行铺设柔和中性灰 `#f2f2f2`（暗色 `rgba(255, 255, 255, 0.06)`）。
- **标题语法**：`#`–`######` 整行使用紫罗兰高亮（浅色 `#7c3aed`，灰蓝/深色 `#c4b5fd`），字号与正文持平、字重 `500`。
- **字体混排**：普通中英文正文保持衬线体；反引号、代码围栏、行内代码、代码块正文、列表/任务符号使用等宽字体。
- **代码块与行内代码**：源码态不做卡片边框和芯片背景，仅保留语法高亮（命令蓝 / 字符串绿 / 注释灰）。

---

## 7. 外部 UI Chrome 规范

- **字体强制**：侧边栏、文件树、标签页、面包屑、菜单、弹窗、状态栏、按钮、表单控件必须使用 `--font-ui`（无衬线体），禁止继承文档衬线体。
- **侧边栏激活项**：圆角 `7px`、柔和灰底（浅色 `#ededed`）、主色文字（`#141413`）；**禁止**橙色焦点框、外描边（`outline`）或左侧彩色粗竖条。
- **分割线**：侧边栏与编辑区之间、标签栏与内容区之间使用单一 `1px` 细灰线 `#e5e5e5`。
- **标签页**：容器背景 `#fafafa`，激活标签页白底 + `1px` 极细边框（`box-shadow: inset 0 0 0 1px`），圆角 `7px`。

---

## 8. 跨客户端架构与约束

### 8.1 Typora（`typora/claude-like/`）

```text
typora/claude-like/
├── base.css               # 公共 @font-face、结构、排版、组件与源码视图规则
├── claude-like.css        # @import "./claude-like/base.css"; + 浅色变量
├── claude-like-grey.css   # @import "./claude-like/base.css"; + 灰蓝变量
└── claude-like-dark.css   # @import "./claude-like/base.css"; + 深色变量
```

- `scripts/install-typora.sh` 将三套入口 CSS 安装至 `<THEMES_DIR>/`，并将 `base.css` 与字体安装至 `<THEMES_DIR>/claude-like/` 与 `<THEMES_DIR>/claude-like/fonts/`。
- `base.css` 内的 `@font-face` 相对路径为 `./fonts/<name>.ttf`（按 CSS 规范相对 `base.css` 自身解析）。
- 变体文件**只定义** `:root` 变量及少量不可变量化的变体覆盖（如暗色下拉/弹出底色、阴影透明度、`nav-group-item.active` 文字色）；结构或组件规则必须写在 `base.css` 中。

### 8.2 Obsidian（`obsidian/claude-minimal/`）

- 作为 `Minimal` 主题之上的单文件 CSS snippet：`obsidian/claude-minimal/Claude for Minimal.css`。
- 必须同时覆盖 `Minimal` 的基础 HSL 变量（`--base-*`、`--accent-*`）与语义变量，防止 `Minimal` 计算出残留的暖色或橙色。
- 必须显式给 `.nav-file-title` / `.tree-item-self` 设置 `color: var(--nav-item-color)`，避免暗色模式下文字回退为默认黑色。

---

## 9. 变更与验收清单

每次修改设计或主题样式后，应按以下条目核对：

- [ ] 浅色模式无暖米白底色、无橙红强调色、无侧栏粗焦点框。
- [ ] 文档内外字体严格分离（正文/标题衬线，UI 无衬线，代码等宽 + 宋体中文回退）。
- [ ] 标题与表格使用等高数字（无 `oldstyle-nums`）。
- [ ] 行内代码为浅灰小圆角底深炭色字，代码块为白底细灰框 + 蓝/绿语法高亮且无嵌套内边距问题。
- [ ] 表格无顶部粗线、无竖线、无斑马纹，仅保留水平细线。
- [ ] 源码模式标题紫色、当前行浅灰、行号弱化、行内代码无背景框。
- [ ] 灰蓝与深色变体可读性正常（尤其是暗色侧边栏非激活项文字对比度）。
- [ ] 同步更新本文档中的对应 token，保持规范与实现一致。
