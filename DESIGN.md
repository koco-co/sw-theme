# sw-theme Design Specification

> 本文件是 `sw-theme` 仓库的唯一公共设计规范（Single Source of Truth）。  
> 视觉基准：仓库原型图 `docs/assets/claude-native-style.png`（`SHOWCASE.md` 的 Claude 原生渲染长图）。
> 所有客户端主题（Typora、Obsidian 及后续新增平台）在配色、字体、排版节奏、Markdown 组件、源码视图与外壳 UI 上均应以本文档为准。

> **当前实现状态**：Typora（`typora/claude-like/base.css` 三套变体共享结构）与 Obsidian Light 阅读态均已按原型图完成标题间距、列表、引用、表格、分割线、代码块的对齐；其中 Light 使用原型实测的浅色 token，Grey / Dark 保留各自配色。Obsidian Light 阅读态同步为 680px 版心（相对居中右移 10px）、隐藏 inline title；Light 阅读态 Properties 改用 Obsidian/Minimal 原生面板（显示类型图标、标签胶囊与添加按钮），Dark 阅读态与 Live Preview 保留自定义紧凑双列；Obsidian Live Preview 的代码块仍保留 12px 圆角。

---

## 1. 设计原则

1. **文档优先，界面退后（Editorial Quietness）**
   - 浅色模式以纯白画布（`#ffffff`）与低透明度中性灰层级（`#fafafa` / `#f2f2f2` / `#e6e6e6`）为主，外壳采用 `1px` 细线（`#ebebeb`）分隔，不引入暖米白底色或高饱和品牌强调色。
2. **内外语义分离（Serif Prose vs. Sans Chrome vs. Mono Source）**
   - **预览态文档内部**（正文、标题、表格、引用）：使用偏纤细的衬线体（西文衬线 + 中文宋体）。
   - **外壳 UI**（侧边栏、标签页、工具栏、面包屑、弹窗、菜单、状态栏、Properties/Frontmatter、代码块语言标签、Mermaid 标签）：使用干净的无衬线体（西文无衬线 + 系统黑体）。
   - **代码与源码语境**（行内代码、代码块、源码视图全文与行号槽）：统一使用等宽字体，中文回退衬线宋体以保持基线和谐。
3. **克制的层级（Hairline & Subtle Weight）**
   - 标题与强调统一使用半粗字重（`600`），通过紧凑字号梯度（H1 `22px` → H6 `14px`）、细灰水平分割线（Typora Light 表头 `#cecece`、行间 `#e0e0e0`）与留白建立秩序；引用块去底色仅留左侧 `4px` 竖条，自定义 Frontmatter / Properties 去卡片边框仅留键值留白（Obsidian Light 阅读态使用原生 Properties 面板）。
4. **结构一致，色板可换（Token-Driven Variants）**
   - 浅色（Light）严格 1:1 复刻 Claude.ai 实测值；灰蓝（Grey）与深色（Dark）保留各自底色氛围，同步同一套布局、字号、字重、圆角、间距、组件规则及抬升后的多色 Shiki 语法色阶。

---

## 2. 字体系统（Typography）

### 2.1 字体栈

| 语义角色 | CSS Token（Typora / Obsidian） | 字体栈（按优先级） | 用途 |
| --- | --- | --- | --- |
| 正文与标题 | `--font-body` / `--claude-font-text` | `"Anthropic CJK Punctuation", "Anthropic Serif Web", "Songti SC", "Noto Serif SC", "Noto Serif CJK SC", "Source Han Serif SC", Georgia, "Times New Roman", serif` | 预览态文档正文、H1–H6、表格、引用 |
| 外部 UI | `--font-ui` / `--claude-font-interface` | `"Anthropic Sans Web", "PingFang SC", "Hiragino Sans GB", "Noto Sans CJK SC", "Source Han Sans SC", "Microsoft YaHei", -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif` | 侧边栏、标签页、顶栏/工具栏、按钮、弹窗、菜单、状态栏、Properties/Frontmatter、代码块语言标签、Mermaid 节点文字 |
| 等宽代码 | `--font-mono` / `--claude-font-code` | `"Anthropic Mono Web", Menlo, Monaco, "SF Mono", Consolas, "Songti SC", "Noto Serif SC", monospace` | 行内代码、代码块、源码视图全文与行号槽 |

> **约束**：
> - 中文正文优先 `Songti SC`（macOS 预装，与 Claude 实测 `--font-cjk-serif-sc` 顺序一致），以 `Noto Serif SC` 作可选系统兜底（不再随仓库分发）。
> - 通过 `Anthropic CJK Punctuation` `@font-face`（`unicode-range: U+2014, U+2026`，分别映射 `HiraginoSansGB-W3/W6` 与 `NotoSansCJKsc`）确保破折号 `—` 与省略号 `…` 保持全角宽度。
> - 仓库随附的 `fonts/anthropic/*.ttf` 目前为 Regular-400 单字重静态提取文件（无 `fvar`），故保持 `font-synthesis-weight: auto`；如需真实多字重且开源可分发的替代方案，见 `README.md` / 后续字体替换评估。
> - Obsidian snippet 直接声明并强制应用以上字体栈，确保任意 Vault 开箱即用；**禁止**将侧边栏、标签页、面包屑、工具栏等外壳 UI 误指向衬线体。
> - 代码与源码内中文回退 `"Songti SC", "Noto Serif SC"`，保证 `"报告.pdf"`、`` `入.pdf 出.pdf` `` 等中英混排协调。
> - 代码语境（`code` / `pre`）显式禁用连字：`font-variant-ligatures: none; font-feature-settings: "calt" 0, "liga" 0;`。

### 2.2 字号、字重与行高层级

基准正文字号：Typora 与 Obsidian 均对齐 Claude Artifact 实测 `15px`（`--cds-font-size-prose: 0.9375rem`）；`.font-claude-response-body` 实测正文行高 `24px`（`1.6`），`grid gap-3` 为 `12px`。

| 元素 | 字号（15px 基准） | 字重 | 行高 | 上间距 | 下间距 | 其他 |
| --- | --- | --- | --- | --- | --- | --- |
| 正文（Body / `p`） | `1em`（`15px`） | `400` | `1.6` | `0` | `0.8em`（`12px`） | `letter-spacing: 0`；段前距由前块 margin 控制 |
| H1 | `1.467em`（`22px`） | `600` | `1.2` | `1.03em`（`22.7px`） | `0.41em`（`9px`） | 禁止 `oldstyle-nums` |
| H2 | `1.2em`（`18px`） | `600` | `1.47` | `1.083em`（`19.5px`） | `0.39em`（`7px`） | 等高数字；紧跟 H3 时上边距 `15px` |
| H3 | `1.067em`（`16px`） | `600` | `1.5` | `1.219em`（`19.5px`） | `0.5625em`（`9px`） | 等高数字 |
| H4 | `1.067em`（`16px`） | `600` | `1.5` | `1em`（`16px`） | `0.5625em`（`9px`） | 等高数字 |
| H5 | `0.933em`（`14px`） | `600` | `1.43` | `1.143em`（`16px`） | `0.57em`（`8px`） | 禁用 `small-caps` |
| H6 | `0.933em`（`14px`） | `600` | `1.43` | `1.143em`（`16px`） | `0.57em`（`8px`） | 主文字色（`#191919`），禁用 `small-caps` |
| 加粗（`strong` / `b`） | 继承 | `600` | 继承 | — | — | 使用标题主色（`#191919`） |
| 表格（`th` / `td`） | `0.933em`（`14px`） | `600` / `400` | `1.7` | — | — | 衬线体，等高数字 |
| 行内代码（Inline Code） | `0.9em` | `400` | `1.2` | — | — | 不加粗、不染红、禁用连字 |
| 代码块（Code Block） | `0.933em`（`14px`） | `400` | `1.625` | `8px` | `20px` | 禁用连字；Typora Light 原型值 |
| 代码块语言标签 | `0.75rem`（`12px`） | `400` | `1.2` | — | — | 无衬线 UI 字体 |
| 数学公式（MathJax） | 行内 `1.12em` / 块级 Obsidian `1.11em`、Typora `1.12em` | `400` | 引擎默认 | — | — | 对齐 Claude KaTeX 视觉高度 |
| 脚注（Footnotes） | `1em`（`15px`） | `400` | `1.6` | — | — | 主文字色、无顶线、行内 `sup` 无灰底徽章 |
| 源码态全文 | `0.8em`（`12px`） | `400` | `1.833`（`22px`） | — | — | 全等宽，行号槽 `12px`，字距 `0` |

**数字排版约束**：正文、标题、表格统一使用 `font-variant-numeric: lining-nums tabular-nums;`（`font-feature-settings: "lnum" 1, "onum" 0;`），严禁开启 `oldstyle-nums`。

---

## 3. 色彩系统（Color Palette）

### 3.1 浅色模式（Light — Claude.ai Artifact 实测基准）

| 语义 | 色值 | 说明 / 用途 |
| --- | --- | --- |
| 画布主背景 | `#ffffff` | 文档编辑区、阅读区、代码块与面板主背景（`--cds-surface-1`） |
| 侧边栏底色 | `#fafafa` | 左侧边栏底色（`--cds-surface-sidebar`） |
| 顶栏 / 工具栏底色 | `#ffffff` | 标签栏、工具栏、窗口顶栏、功能栏底色（`--cds-page-bg`） |
| 标题主色 / 强文字 | `#191919` | H1–H6、加粗文本、表头、链接主色（`--cds-text-primary: #000000e6`） |
| 正文主色 | `#191919` | 正文、表格内容、脚注、行内代码文字（`--cds-text-primary`） |
| 次要文字 | `#666666` | 引用文字、Frontmatter 键名、行号、次级控件（`--cds-text-secondary: #0009`） |
| 弱化文字 | `#878787` | 辅助说明、占位符、图标（`--cds-neutral-400`） |
| 代码语言标签 | `#666666` | 代码块左上角语言提示（如 `bash`） |
| 细边框 / 分割线 | `#ebebeb` | 外壳与面板分割线、源码行号右竖线；Obsidian 外壳强/细边框变量保留此值，不再承担预览组件线色 |
| 强边框 / 表头底线 | `#d0d0d0` | 外壳强边框、焦点边框、悬停态强调边框；预览表头底线改用下方 `#cecece` |
| Typora / Obsidian Light 代码块底色 | `#fffefe` | 浅色预览态代码块背景（Typora `--code-bg-color` / Obsidian `--claude-code-bg`，原型实测） |
| Typora / Obsidian Light 代码块边框 | `#ebeaea` | 浅色预览态代码块 `1px` 边框（Typora `--code-border-color` / Obsidian `--claude-code-border`，原型实测） |
| Typora / Obsidian Light 表格表头底线 | `#cecece` | 浅色预览态 `th` 下方 `1px` 强线（`--table-border-strong-color` / `--claude-table-border-strong`） |
| Typora / Obsidian Light 表格行底线 | `#e0e0e0` | 浅色预览态数据行下方 `1px` 细线（`--table-row-border-color` / `--claude-table-row-border`） |
| Typora / Obsidian Light `hr` 线 | `#e0e0e0` | 浅色预览态分割线（`--hr-color` / `--claude-hr-color`） |
| 悬停底色 | `#f2f2f2` | 列表项、按钮、导航项悬停、复制按钮底色（`--cds-fill-ghost-hover: #0000000d`） |
| 导航选中底色 | `#e6e6e6` | 侧边栏当前文件圆角条、分段切换轨道（`--cds-fill-ghost-selected: #0000001a`） |
| 源码当前行高亮 | `#f2f2f2` | 源码视图激活/悬停行整行底色 |
| 行内代码底色 | `#f2f2f2` | 行内代码芯片背景（无边框） |
| 引用左竖条 | `#e6e6e6` | 引用块左侧 `4px` 竖条（`border-neutral-800/10`） |
| 中性强调色 | `#191919` | 焦点态、偏好设置高亮（无橙红品牌强调） |
| 文本选区 | `rgba(0, 0, 0, 0.10)` | 中性灰选区 |
| 链接下划线 | `rgba(25, 25, 25, 0.40)` | 悬停时过渡为 `currentColor` |
| 表格行悬停 | `rgba(0, 0, 0, 0.02)` | 极轻微悬停提示 |
| 任务勾选框 | `#d1d1d1` | 未勾选边框与已勾选填充色（实测 disabled 复选框） |
| Mermaid 节点底色 | `#f0f0f0` | 流程图节点填充背景 |

### 3.2 灰蓝与深色变体（Grey / Dark）

深色（Dark）严格 **1:1 复刻 Claude.ai `data-mode="dark"` 实测色板**；灰蓝（Grey）保留既有灰蓝底色氛围，同步结构、组件规则与多色语法色阶。

| 语义 | Typora Grey | Typora Dark | Obsidian Dark |
| --- | --- | --- | --- |
| 画布主背景 | `#444a52` | `#191919` | `#191919` |
| 侧边栏背景 | `#3d434a` | `#1f1f1f` | `#1f1f1f` |
| 窗口 / 顶栏底色 | `#474d55` | `#191919` | `#191919` |
| 标题主色 | `#ecf0f5` | `#eeeeee` | `#eeeeee` |
| 正文主色 | `#dde2e7` | `#eeeeee` | `#eeeeee` |
| 次要文字 | `#b4bcc5` | `#9b9b9b` | `#9b9b9b` |
| 细边框 / 分割线 | `rgba(236, 240, 245, 0.14)` | `rgba(255, 255, 255, 0.10)` | `rgba(255, 255, 255, 0.10)` |
| 中性强调色 | `#cbd5e1` | `#eeeeee` | `#eeeeee` |
| 导航选中底色 | `rgba(255, 255, 255, 0.15)` | `rgba(255, 255, 255, 0.15)` | `rgba(255, 255, 255, 0.15)` |
| 行内代码底色 | `rgba(255, 255, 255, 0.10)` | `rgba(255, 255, 255, 0.075)` | `rgba(255, 255, 255, 0.075)` |
| 代码块背景 | `#495059` | `#1c1c1c` | `#1c1c1c` |
| 代码块边框 | `rgba(236, 240, 245, 0.14)` | `rgba(255, 255, 255, 0.10)` | `rgba(255, 255, 255, 0.10)` |
| 源码当前行高亮 | `rgba(255, 255, 255, 0.075)` | `rgba(255, 255, 255, 0.075)` | `rgba(255, 255, 255, 0.075)` |

### 3.3 语法高亮与源码着色（Shiki 多色色阶）

| Token 类别 | 浅色模式（实测） | 灰蓝模式（Grey） | 深色模式（Dark 实测） | 说明 |
| --- | --- | --- | --- | --- |
| 默认代码文字 | `#14181f` | `#e2e7ec` | `#eaecf0` | 无语言纯文本、普通变量 |
| 标点 / 操作符 / 括号 | `#2b303b` | `#cbd5e1` | `#d3d7de` | `{}`、`@`、`:`、`- ` |
| 注释 / Meta | `#6e7687` | `#b8c2cc` | `#818898` | `# ...`、`/* ... */`、`<!-- ... -->` |
| 源码态标题（`#`–`######`） | `#8100c2` | `#d8b4fe` | `#cc7bf4` | 仅在源码模式启用，整行紫罗兰 |
| 关键字 / CSS 单位 | `#8100c2` | `#d8b4fe` | `#cc7bf4` | `from`、`interface`、`const`、`for`、`if` |
| 函数 / 命令 / 内建 | `#0051c2` | `#93c5fd` | `#70b8ff` | `pip`、`python3`、`dataclass`、`verify_assets` |
| 字符串 / 正则 / Diff `+` / 链接文本 / YAML 值 | `#008000` | `#86efac` | `#9be963` | `"..."`、`'...'`、`+ --claude-...`、`[x]` |
| 数字 / 布尔 / 常量 / URL / 转义 | `#008080` | `#5eead4` | `#5eeded` | `True`、`1.68`、`#e5e5e5`、`./DESIGN.md`、`\*` |
| 类型 / 类名 | `#b34a00` | `#fdba74` | `#fbad60` | `ThemeVariant`、`ThemeToken`、`str`、`list` |
| 参数 | `#b84f05` | `#fcd34d` | `#f7ab5f` | `frozen`、`token` |
| 属性 / JSON 键 / YAML 键 / 标签 | `#b80a18` | `#fca5a5` | `#f47b85` | `title`、`role`、`"theme"`、`border`、`pre` |
| CSS 类选择器 / Diff `-` | `#bd0f1e` | `#fda4af` | `#f07580` | `.md-fences`、`- --claude-...` |
| 源码行号槽 | `#666666` | `#b4bcc5` | `#818181` | 右对齐，右侧 `1px` 细竖线 |

---

## 4. 间距、版心与圆角（Layout & Radii）

### 4.1 版心宽度（Typora `#write`）

对齐 Claude Artifact `max-w-3xl`（`768px`）与 `px-11`（`44px`），正文内容区宽 `680px`。

| 视口 | 最大宽度 | 内边距 |
| --- | --- | --- |
| ≤ `768px` | `100%` | `16px 24px 84px` |
| 默认 | `768px` | `24px 44px 104px` |
| ≥ `1400px` | `768px` | `24px 44px 104px` |

- Obsidian Light 阅读态：版心宽 `680px`，相对阅读视口居中右移 `10px`（复刻原型左侧留白 `144px` / 右侧 `123.5px` 的不对称），隐藏 inline title；Typora 保持居中。

### 4.2 圆角刻度

| 层级 | 圆角值 | 用途 |
| --- | --- | --- |
| `xs` | `4px` | 行内代码芯片、任务复选框、标签 Pill |
| `sm` | `8px` | 侧边栏选中项、标签页、分段切换、输入框、按钮、Tooltip、Typora Light / Obsidian Light 阅读态代码块 |
| `md` | `12px` | Mermaid 卡片、TOC、弹窗、Quick Open、Obsidian Live Preview 代码块 |
| `lg` | `12px` | 大型浮层或扩展卡片 |
| 引用块 | `0` | 无底色、无圆角，仅左侧 `4px` 竖条 |

### 4.3 动效与滚动条

- 交互过渡：`140ms ease`；在 `prefers-reduced-motion: reduce` 下收敛为 `1ms linear`。
- 滚动条：细条（`8px`，`scrollbar-width: thin`），透明轨道，中性灰滑块（浅色 `rgba(31, 30, 29, 0.35)`）。

---

## 5. Markdown 组件规范

### 5.1 标题与强调

- 标题保持紧凑梯度（H1 `22px` / H2 `18px` / H3–H4 `16px` / H5–H6 `14px`），字重统一 `600`。
- 加粗（`strong` / `b`）使用 `600` 半粗与标题主色（`#191919`）。
- 链接保持正文主色 `#191919`，细下划线（`1px`、`text-underline-offset: 2px`、`rgba(25, 25, 25, 0.40)`），悬停过渡至 `currentColor`。
- 删除线（`del` / `s`）文字与划线均使用次要灰（`#666666`）。
- 脚注区域（`.footnotes` / `section.footnotes`）对齐正文：`1em`、`line-height: 1.6`、主文字色、无顶线；行内角标 `sup` 仅保留细下划线数字，不使用灰底徽章。

### 5.2 列表、任务列表与引用

- 无序/有序列表左缩进 `2.133em`（`32px`），列表项内边距 `0.533em`（`8px`），行间 `0.267em`（`4px`），上下外边距 `0.5em 0 2.133em`（Typora / Obsidian Light：上 `7.5px`、下 `32px`）。对齐原型：**全部层级无序列表均使用实心圆点 `disc`**，**全部层级有序列表均使用数字 `decimal`**。
- 无序列表圆点与正文同色（`currentColor`，浅色 `#191919` / 深色 `#eeeeee`）；Obsidian 须显式覆盖 `--list-marker-color`。
- 任务列表复选框：`14px × 14px` 圆角方形（`4px` 圆角），未勾选 `1px solid #d1d1d1` 透明底，已勾选 `#d1d1d1` 填底 + 白色对勾（浅色实测）；已勾选项正文保持正常文字色，不添加删除线。
- 引用块（`blockquote`）：左侧 `4px solid #e6e6e6`（`border-neutral-800/10`）、**无背景色、无圆角**、左缩进 `8px`、上下外边距 `6px 0 12px`（Typora Light 原型值）、内边距 `0 0 0 16px`、内部列表缩进 `1.33em`，文字取次要灰 `#666666`。

### 5.3 行内代码（Inline Code）

- 统一采用 `#f2f2f2` 浅灰底 + `#191919` 深炭字 + `4px` 圆角 + `1px 4px` 内边距 + `0.9em` 字号 + 无边框，禁用连字。
- 仅在阅读态与 Live Preview 中显示背景芯片；**源码模式（非 Live Preview）**下保持无背景纯等宽文本。

### 5.4 代码块（Fenced Code Block）

- 容器（Typora / Obsidian Light 原型值）：`#fffefe` 底 + `1px solid #ebeaea` 细边框 + `8px` 圆角 + 无阴影，禁用连字；Typora 外边距 `8px 0 20px`，Obsidian Light 阅读态外边距 `14px 0 24px`（相邻代码块 `11px`、代码块后 `h2` 上边距 `35px`、代码块后 `hr` 上边距 `20px`，以贴合原型段间距）。Obsidian Live Preview 仍保留 `12px` 圆角。
- 内边距：`14px 22px`（带 `lang` 标签时头部 `padding-top: 44px`，左上角 `top: 16px; left: 14px` 显示 `12px` 无衬线次要灰语言标签）；原型实测代码正文距左边框约 `24px`。
- Obsidian Light 阅读态代码字号固定 `14px`（`line-height: 1.625`），与原型 4 行 bash 块高约 `152px`、6 行无语言块高约 `166.5px` 对齐；Typora 以 `0.933em` 约等于 `14px`。
- 换行策略（对齐原型）：有语言标记的代码块使用 `white-space: pre` + `overflow-x: auto`（横向滚动不折行）；无语言标记纯文本块使用 `white-space: pre-wrap; word-break: normal; overflow-wrap: normal; overflow-x: visible;`，并放开内层 `.CodeMirror` / `.CodeMirror-scroll` 的裁剪，使长连续 token 不折行且可延伸至右侧内边距，完整显示。
- 嵌套重置：代码块内的 `code` / `pre` 必须清零 `background`、`border`、`padding` 与 `margin`。
- Obsidian CM6 Live Preview 通过 `.HyperMD-codeblock` 逐行绘制 `border-inline`，仅在 `.HyperMD-codeblock-begin` / `.HyperMD-codeblock-end` 绘制上下边框与 `12px` 圆角。

### 5.5 表格（Table）

- 宽度 `100%`，`border-collapse: collapse`，背景透明，字号 `0.933em`，行高 `1.7`，底部外边距 `42px`（Typora / Obsidian Light 原型值）。Obsidian Light 阅读态表格包裹层宽 `680px`、`padding: 0`、`margin-bottom: 42px`，内部 `table` 满宽且 `margin: 0`；Typora 由 `.md-table-fig` / `figure.table-figure` 承担底部 `42px`。
- **仅保留水平细分割线**：Typora / Obsidian Light 表头下方 `1px solid #cecece`（强 hairline），数据行下方 `1px solid #e0e0e0`（细 hairline），末行无底线；**无顶线、无竖线、无斑马纹**。
- 表头 `th`：`font-weight: 600`、顶部对齐、`padding: 8px 16px 8px 0`；单元格 `td`：`font-weight: 400`、顶部对齐、`padding: 8px 16px 8px 0`；末列 `padding-right: 0`。
- 不得对 `th`/`td` 使用 `text-align: left !important`，以免破坏 `:---:` / `---:` 对齐语义。

### 5.6 分割线与 Frontmatter / Properties

- `hr`：`1px` 实线。Typora / Obsidian Light 颜色 `#e0e0e0`（Typora `--hr-color` / Obsidian `--claude-hr-color`），默认外边距 `20px 6px 37px`，并按前邻块微调上边距：普通段落/引用 `23px`、含列表的引用 `35px`、列表 `41px`、表格 `49px`、代码块 `20px`、数学块 `33px`。Obsidian 显式覆盖 `--hr-thickness: 1px`，并将原有 `24px` 上下边距改为上述原型值。
- **Obsidian Light 阅读态 Properties（有意偏离原型）**：在 `body.theme-light .markdown-preview-view` 中不再套用 Claude 双列重排，交还 Obsidian / Minimal 原生 Properties：显示“笔记属性”标题、按属性类型自动生成的图标（文本、日期、标签、数字等）、日期链接图标、标签胶囊与“添加笔记属性”按钮，并保留原生 hover / focus / 编辑控件；因此属性名保持 Obsidian 原生小写形式，而非原型首字母大写。阅读视口顶部留白 `50px` 并隐藏 inline title，680px 版心保持不变。
- **Obsidian Dark 阅读态与 Live Preview（含 Light / Dark）Properties**：通过 `:is(body.theme-dark, .markdown-source-view) .metadata-container` 限定，仅在这些视图保留自定义 Claude 双列 subgrid：`grid-template-columns: 4.5em minmax(0, 1fr)`、列距 `32px`、行距 `16px`、上/下边距 `1.6em` / `2.4em`（16px 基准下 `25.6px` / `38.4px`），行高约 `32.6px`；左列无衬线 `0.8em`（`12.8px`）次要灰首字母大写键名，右列无衬线 `1em`（`16px`）主文字色，隐藏类型图标、标题与添加按钮，标签去芯片背景逗号分隔，日期链接图标默认隐藏（悬停行时显示）。（注：Obsidian 将日期渲染为 `YYYY/MM/DD`、将 `1.0` 解析为 `1` 属原生属性编辑器行为，纯 CSS 无法改写文本值。）
- **Typora Frontmatter（`pre.md-meta-block`）**：去卡片边框与底色，对齐无衬线与留白（底部 `36px`）。**平台限制说明**：Typora 内部把 YAML Frontmatter 输出为单一纯文本节点（无键值子标签），纯 CSS 主题无法将其重排为双列键值网格。

### 5.7 Callout（Obsidian）与不支持标签

- Claude.ai 预览页将 `> [!NOTE]` 等 Callout 渲染为普通引用块；Obsidian 中 `.callout` 同步收敛为与 `blockquote` 一致的极简形态：**无底色、无外框、无圆角、左侧 `4px` 中性竖条**，标题保持简洁次要灰/主色。
- Claude 预览页不支持特殊渲染的标签（`<details>`、`==高亮==`、`<u>`、`<kbd>`、`<sub>`、`<sup>`、`%%注释%%`）不做额外伪造样式，保留客户端原生行为。

### 5.8 Mermaid 流程图

- 外容器：`1px solid #ebebeb` 边框、`12px` 圆角、`#ffffff` 底色、`16px` 内边距。
- 节点矩形填充 `#f0f0f0`、细边 `#e5e5e5`、直角（`rx/ry: 0`）；连线与箭头使用中性灰 `#b8b8b8`（Obsidian 须覆盖 `svg.pele path:not(.pele-marker)` 与 `path.pele-marker`）；文字使用 UI 无衬线体。

---

## 6. 源码视图规范（Source Code Mode）

适用于 Typora `#typora-source` 与 Obsidian `.markdown-source-view.mod-cm6:not(.is-live-preview)`：

- **全文等宽**：整个源码视图使用 `--font-mono`、`12px`（`0.8em`）、行高 `22px`（`1.833`），与预览态衬线明确区分。
- **行号槽**：与画布同色（无灰底），右对齐弱化文字（浅色 `#666666`），右侧保留 `1px solid #ebebeb` 细竖线分割。
- **激活行**：整行铺设柔和中性灰 `#f2f2f2`（灰蓝/深色 `rgba(255, 255, 255, 0.075)`）。
- **标题语法**：`#`–`######` 整行使用紫罗兰高亮（浅色 `#8100c2`，灰蓝 `#d8b4fe` / 深色 `#cc7bf4`），字号与正文持平、字重 `400`。
- **语法着色**：YAML 键红 `#b80a18` / 值绿 `#008000` / 数字青 `#008080`；链接文本绿 `#008000` / URL 青 `#008080`；HTML 注释灰 `#6e7687`；代码块同步 Shiki 多色配色。
- **无卡片化**：源码态下不做代码块外框、不做行内代码背景芯片。

---

## 7. 外部 UI Chrome 规范

- **字体强制**：侧边栏、文件树、标签页、面包屑、工具栏、菜单、弹窗、状态栏、按钮、表单控件必须使用 `--font-ui`（无衬线体），禁止继承文档衬线体。
- **底色与分割线**：侧栏 `#fafafa`，顶栏/标签栏/工具栏 `#ffffff`，均以单一 `1px solid #ebebeb` 细线分隔。
- **侧边栏激活项**：圆角 `8px`、悬停 `#f2f2f2`、选中 `#e6e6e6`、主色文字 `#191919`；**禁止**橙色焦点框、外描边或左侧彩色粗竖条。
- **标签页与控件**：激活标签页白底 + `1px` 细边（`box-shadow: inset 0 0 0 1px`），圆角 `8px`；分段切换轨道 `#e6e6e6`，滑块 `#ffffff` + 极轻阴影。

---

## 8. 跨客户端架构与约束

### 8.1 Typora（`typora/claude-like/`）

```text
typora/claude-like/
├── base.css               # 公共 @font-face、结构、排版、组件、Mermaid 与源码视图规则
├── claude-like.css        # @import "./claude-like/base.css"; + 浅色变量（Claude 实测）
├── claude-like-grey.css   # @import "./claude-like/base.css"; + 灰蓝变量
└── claude-like-dark.css   # @import "./claude-like/base.css"; + 深色变量
```

- `scripts/install-typora.sh` 将三套入口 CSS 安装至 `<THEMES_DIR>/`，并将 `base.css` 与字体安装至 `<THEMES_DIR>/claude-like/` 与 `<THEMES_DIR>/claude-like/fonts/`。
- `base.css` 内的 `@font-face` 相对路径为 `./fonts/<name>.ttf`。
- 变体文件**只定义** `:root` 变量；结构与组件规则统一写在 `base.css` 中。

### 8.2 Obsidian（`obsidian/claude-minimal/`）

- 作为 `Minimal` 主题之上的单文件 CSS snippet：`obsidian/claude-minimal/Claude for Minimal.css`。
- 同时覆盖 `Minimal` 的基础 HSL 变量（`--base-*`、`--accent-*`）与语义变量，避免残留暖色或橙色。
- 显式给 `.nav-file-title` / `.tree-item-self` 设置 `color: var(--nav-item-color)`，保证暗色模式非激活项可读性。

---

## 9. 变更与验收清单

- [ ] 浅色与深色模式色板、字号、字重、间距、圆角严格匹配 Claude.ai Artifact 实测值。
- [ ] 预览态（衬线）/ 外壳 UI（无衬线）/ 代码与源码态（等宽）字体分离清晰。
- [ ] 标题与表格使用等高数字（无 `oldstyle-nums`），表 7.2 左/中/右对齐正确。
- [ ] Frontmatter / Properties 去框去底色（Obsidian Light 阅读态使用原生 Properties 面板与类型图标），引用块与 Callout 去底色仅留左侧 `4px` 竖条。
- [ ] 行内代码为 `#f2f2f2` 小圆角芯片；Typora Light 代码块为 `#fffefe` 底 `#ebeaea` 细框 `8px` 圆角 + 多色 Shiki 语法高亮。
- [ ] Typora Light 表格表头底线 `#cecece`、行间 `#e0e0e0`，无顶线、无竖线、无斑马纹。
- [ ] 任务列表复选框为圆角方形（`#d1d1d1` 已勾选态），已完成文字无多余删除线。
- [ ] 源码模式全等宽 `12px`、行号右侧细竖线、当前行 `#f2f2f2`、标题紫色 `#8100c2`、行内代码无背景框。
- [ ] Mermaid 外框圆角细边、节点 `#f0f0f0`。
- [ ] 灰蓝与深色变体可读性正常（含暗色侧边栏非激活项对比度）。
- [ ] `./scripts/check.sh` 全部通过。
