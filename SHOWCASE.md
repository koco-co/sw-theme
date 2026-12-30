---
title: Markdown 标签与排版基准测试
date: 2026-12-30
updated: 2026-12-30
tags:
  - markdown
  - theme-test
  - typography
status: ready
version: 1.0
---

# Markdown 标签与排版测试

这是一份用于对比 Typora 与 Obsidian 主题样式的基准文档。它覆盖了常见 Markdown 语法、主流扩展符号与中英数混排场景，可用于同时检查**阅读/预览态**、**Obsidian Live Preview** 与**源码模式**下的字体、字重、间距、颜色、边框和对齐表现。

> **测试建议**：分别在浅色（Light）、灰蓝（Grey）与深色（Dark）模式下打开本文件，并切换源码视图核对 `#` 标题着色、当前行高亮、行号槽与行内代码背景。

---

## 1. 标题层级与数字测试（H1–H6）

重点检查：各级标题字号梯度是否克制、字重是否均衡（无臃肿黑块）、日期与版本号数字是否**等高对齐**（`lining-nums`，不应出现高低错落的 `oldstyle-nums`）。

# 一级标题 H1：Design System 2026-12-30

## 二级标题 H2：排版节奏与间距 0123456789

### 三级标题 H3：Serif Prose & Sans Chrome v2.4.1

#### 四级标题 H4：Inline Code 与代码块规范

##### 五级标题 H5：检查是否误用 small-caps 2026

###### 六级标题 H6：弱化层级与辅助颜色对比度 09:42

---

## 2. 中英数混排与段落节奏

在日常技术文档中，中文汉字、English words 与数字 `2026-12-30` 经常出现在同一行内。好的主题应当让 `Anthropic Serif Web`、`Songti SC`（或 `Noto Serif SC`）与等宽代码 `Anthropic Mono Web` 保持视觉字面大小协调、基线自然对齐，且行距 `1.6` 既不拥挤也不松散。

第二段用于观察段落间距：中文全角标点——包括破折号、省略号……“弯引号”、‘单引号’、「直角引号」、《书名号》与（圆括号）——不应出现明显的挤压或过宽空白。

---

## 3. 行内样式与特殊符号

### 3.1 基础强调与修饰

- **加粗（Bold）**：重点文字应当清晰但不厚重，比如 **扫描版 PDF** 与 **Performance Budget 2026**。
- *斜体（Italic）*：用于术语、书名或轻度强调，例如 *Editorial Quietness* 与 *最小可用原则*。
- ***粗斜体（Bold Italic）***：同时叠加字重与倾斜，例如 ***Important Notice***。
- ~~删除线（Strikethrough）~~：表示废弃或已移除方案，例如 ~~旧暖米白背景 `#faf9f5`~~。
- ==高亮（Highlight）==：常见于 Obsidian 与开启扩展语法的 Typora，应保持克制底色而非刺眼荧光黄。
- <u>下划线（Underline）</u>：通过 HTML 标签渲染，检查下划线粗细与文字基线距离：`text-underline-offset`。
- 行内代码（Inline Code）：
  - 单字符与参数：``uv``、``-o``、``--force``、``v1.2.0``
  - 复合命令：``wc -c``、``grep -n '^#'``、``git status -sb``
  - 中英混排代码：``ocrmypdf 入.pdf 出.pdf``、``./scripts/install-obsidian.sh``
- 快捷键（`<kbd>`）：<kbd>Cmd</kbd> + <kbd>Shift</kbd> + <kbd>P</kbd> 打开命令面板，<kbd>Ctrl</kbd> + <kbd>/</kbd> 切换源码模式。

### 3.2 上标与下标

- HTML 写法（Typora 与 Obsidian 均支持）：水的分子式 H<sub>2</sub>O，质能方程 E = mc<sup>2</sup>，序列下标 x<sub>i+1</sub> 与幂次 2<sup>10</sup> = 1024。
- Markdown 扩展写法（Typora 开启上/下标扩展时渲染，Obsidian 中将保留原始符号以便对比）：H~2~O、x^2^ + y^2^ = r^2^。

### 3.3 注释（渲染态不可见，源码态可见）

下面的 HTML 注释与 Obsidian 注释在预览态中应被隐藏，在源码模式中应以弱化颜色或注释样式呈现：

<!-- 这是一段 HTML 注释：检查源码态注释颜色与隐藏行为（2026-12-30） -->

%% 这是一段 Obsidian 原生注释：在 Typora 中会以纯文本显示，在 Obsidian 预览态中隐藏 %%

*(若预览态中看不到上面两行注释，说明隐藏规则工作正常。)*

### 3.4 转义字符与符号

反引号 \`code\`、星号 \*not italic\*、井号 \#not heading、波浪线 \~not sub\~、脱字符 \^not sup\^、美元符号 \$100。

常用 Unicode 与 Emoji：→ ← ↔ ≠ ≈ ≤ ≥ × ÷ ± • · ✓ ✗ ℹ️ ⚠️

---

## 4. 链接、脚注与引用

### 4.1 超链接

- 行内链接：[sw-theme 设计规范](./DESIGN.md) 与 [GitHub 仓库](https://github.com/koco-co/sw-theme)
- 自动链接：<https://github.com/koco-co/sw-theme>
- 参考式链接：查看 [项目 README][readme-link] 了解安装方式。
- 页内锚点：[跳转到「7. 表格」](#7-表格)
- 脚注示例：语义色与字重控制应以排版文档为准[^design-note]，避免在各个客户端重复硬编码色值[^single-source]。
- Obsidian 扩展语法（仅 Obsidian 解析，Typora 保留文本）：`[[DESIGN]]`、`#theme/test`（此处放在行内代码中避免产生真实标签噪声）。

[readme-link]: ./README.md
[^design-note]: 参考根目录 `DESIGN.md` 中的字号、字重与中性灰配色约束。
[^single-source]: Typora 三套主题已抽离公共 `typora/claude-like/base.css` 作为单一实现源。

### 4.2 引用块（Blockquote）

> 单层引用：好的文档主题应当像纸页一样安静，把视觉权重让给文字本身。

> 多段引用第一段：引用块左侧应使用克制的中性灰竖条，避免刺眼的粗橙边框或过重的投影。
>
> 多段引用第二段：内含 `inline code`、**加粗重点** 与 [超链接](./DESIGN.md)。
>
> > 嵌套引用：检查二层缩进、竖条对齐与文字可读性。
>
> - 引用内的列表项一
> - 引用内的列表项二

---

## 5. 警告框 / Callout（Obsidian 渲染卡片，Typora 降级为引用）

> [!NOTE] Note · 说明
> 用于补充背景信息、设计前提或版本说明，左侧语义条应保持低饱和蓝色。

> [!TIP] Tip · 提示
> 安装字体后完全重启 Typora 或 Obsidian，确保 `Anthropic Serif Web`、`Anthropic Sans Web` 与 `Anthropic Mono Web` 生效。

> [!IMPORTANT] Important · 重要
> 文档外部 UI（侧边栏、标签页、面包屑）必须使用无衬线字体，避免被正文字体变量覆盖。

> [!WARNING] Warning · 警告
> 切勿在源码态以外开启 `oldstyle-nums`，否则日期如 `2026-12-30` 与表格数字会出现明显错落。

> [!CAUTION] Caution · 危险
> 修改公开仓库前检查验证截图中是否包含个人笔记、Token 或本地敏感路径。

> [!BUG] Bug · 缺陷复盘
> 此前 Obsidian 深色模式下 `.tree-item-self` 未显式声明 `color: var(--nav-item-color)`，导致侧栏非激活文件呈黑色难以辨认。

---

## 6. 列表（无序、有序与任务列表）

### 6.1 无序列表

- **扫描版 PDF**：MarkItDown 默认不做 OCR。改用本机 OCR（如 `ocrmypdf 入.pdf 出.pdf` 后再转换），或把页面转成图片直接查看。
- **图片**：不带大模型时最多得到 EXIF 信息。能看图就直接看图。
  - 二级嵌套：检查缩进与项目符号对齐
  - 二级嵌套：内含 *斜体* 与 `png / jpg / webp`
    - 三级嵌套：检查行高与紧凑度
- **旧版 `.doc` / `.ppt`**：先用 `soffice --headless --convert-to docx 文件.doc`（`ppt` 同理转 `pptx`）。
- **加密文件**：向用户要解密后的版本。

### 6.2 有序列表

1. 先运行 `./scripts/check.sh` 做语法与 token 对齐检查。
2. 分别执行安装脚本同步到本机应用目录：
   1. Typora：`./scripts/install-typora.sh`
   2. Obsidian：`./scripts/install-obsidian.sh /path/to/Vault --with-fonts`
3. 重启客户端并在预览态、Live Preview 和源码模式下逐项对照。

### 6.3 任务列表（Task List）

- [x] 建立 `DESIGN.md` 公共视觉设计规范
- [x] 提取 Typora 三套主题公共样式至 `base.css`
- [x] 配置 `./scripts/check.sh` 与 GitHub Actions 自动校验
- [ ] 在 Typora 实机菜单切换 Light / Grey / Dark 并导出 PDF 目检
- [ ] 在 Obsidian 实机检查 Live Preview 代码块边框与 Callout 显示
  - [x] 浅色模式侧边栏激活圆角条
  - [ ] 深色模式长时间阅读对比度复核

---

## 7. 表格

### 7.1 状态说明表（左对齐，检查无顶线 / 无竖线 / 仅水平细线）

| 状态 | 含义 | 下一步 |
| --- | --- | --- |
| OK | 已写出 | 读取 `.md` |
| CHECK | PDF 只提取到很少文字 | 对照原文件确认是否为扫描件 |
| EMPTY | 没有文字，未写文件 | 见下方“解析不了的情况” |
| SKIP | 目标已存在或本来就是 md | 问用户是否覆盖，同意后加 `--force` |
| FAIL | 转换报错 | 按错误信息处理，如实告诉用户 |

### 7.2 对齐与数字等宽测试表（左 / 中 / 右对齐）

| 组件 | 浅色基准 | 字重 | 行高 | 验收状态 |
| :--- | :---: | :---: | ---: | ---: |
| **Body** | `#191919` | `400` | 1.60 | 100% |
| **Heading H2** | `#191919` | `600` | 1.47 | 98.5% |
| **Inline Code** | `#f2f2f2` | `400` | 1.20 | 100% |
| **Table Cell** | `transparent` | `400` | 1.70 | 99.2% |
| **Source Active** | `#f2f2f2` | `400` | 1.833 | 100% |

---

## 8. 代码块与语法高亮

### 8.1 Bash（检查左上角语言标签、蓝色命令与绿色字符串）

```bash
# 没有 uv 时，在虚拟环境里安装后运行
pip install 'markitdown[pdf,docx,pptx,xlsx,xls,outlook]'
python3 convert.py "报告.pdf"
./scripts/check.sh --verbose
```

### 8.2 Python

```python
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class ThemeVariant:
    name: str
    bg: str
    text: str
    font_size: float = 15.5


def verify_assets(root: Path) -> list[str]:
    """Check whether required theme stylesheets exist."""
    missing = []
    for rel in ("DESIGN.md", "typora/claude-like/base.css"):
        if not (root / rel).is_file():
            missing.append(rel)
    return missing
```

### 8.3 TypeScript

```typescript
interface ThemeToken {
  readonly role: "prose" | "ui" | "mono";
  family: string;
  lineHeight: number;
}

const proseToken: ThemeToken = {
  role: "prose",
  family: "Anthropic Serif Web, Songti SC",
  lineHeight: 1.68,
};

export const formatToken = (token: ThemeToken): string =>
  `${token.role}: ${token.family} (${token.lineHeight})`;
```

### 8.4 JSON

```json
{
  "theme": "claude-like",
  "palette": "light",
  "background": "#ffffff",
  "accent": "#404040",
  "radius": {
    "xs": 5,
    "sm": 7,
    "md": 10
  }
}
```

### 8.5 CSS

```css
/* 代码块：纯白卡片 + 细灰边框 */
pre.md-fences {
  border: 1px solid #e5e5e5;
  border-radius: 10px;
  background-color: #ffffff;
  color: #1f1f1f;
}
```

### 8.6 Diff

```diff
- --claude-code-text: #8a2424;
- --claude-heading-numeric-variant: oldstyle-nums proportional-nums;
+ --claude-code-text: #1f1f1f;
+ --claude-heading-numeric-variant: lining-nums tabular-nums;
```

### 8.7 无语言标记的纯文本代码块（检查正文绝不应整块染红）

```
为文档预览主题检查纯文本代码块表现：
- 所有普通文字应保持中性深灰（浅色 #1f1f1f / 深色浅灰白），不得整块变成红色。
- 中文与英文混排、URL（https://github.com/koco-co/sw-theme）和路径（src/client/styles/*.css）应清晰易读。
- 长行横向滚动测试：abcdefghijklmnopqrstuvwxyz0123456789_ABCDEFGHIJKLMNOPQRSTUVWXYZ_0123456789_end
```

---

## 9. 数学公式（LaTeX）

### 9.1 行内公式

- 质能方程：$E = mc^2$
- 等差数列求和：$\sum_{i=1}^{n} i = \frac{n(n+1)}{2}$
- 时间复杂度：$\mathcal{O}(n \log n)$ 与空间复杂度 $\mathcal{O}(1)$
- 希腊字母与集合：$\alpha, \beta, \gamma, \lambda \in \mathbb{R}$，$\forall x \in A,\ x \ge 0$

### 9.2 公式块

$$
x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}
$$

$$
\int_{-\infty}^{+\infty} e^{-x^2}\,\mathrm{d}x = \sqrt{\pi}
$$

$$
\mathbf{A} = \begin{pmatrix}
1 & 0 & 2 \\
0 & 3 & -1 \\
4 & 2 & 5
\end{pmatrix}
$$

---

## 10. 其他扩展元素（折叠块、Mermaid 与图片占位）

### 10.1 HTML 折叠块（`<details>`）

<details>
<summary>点击展开：检查折叠块标题与内部排版样式</summary>

折叠块内部可以包含 **加粗**、`inline code`、列表与表格：

- 第一项：验证内边距是否舒适
- 第二项：验证背景与边框层次是否与主题一致

</details>

### 10.2 Mermaid 流程图

```mermaid
flowchart LR
  A["DESIGN.md 规范"] --> B["Typora base.css"]
  A --> C["Obsidian Snippet"]
  B --> D["check.sh 自动校验"]
  C --> D
  D --> E["CI 通过"]
```

### 10.3 图片语法参考

为避免仓库内引入无意义占位图或死链，这里不嵌入不存在的本地图片；测试图片圆角、说明与居中等样式时，可临时取消下方注释并替换为本地图片路径：

<!-- ![示例图片说明](./path/to/image.png) -->

---

## 11. 源码模式对照检查清单

切换到 **源码模式**（Typora `源代码模式` / Obsidian `Source mode`，非 Live Preview）后核对：

- [ ] 左侧行号槽与画布同色、颜色弱化，右侧保留 `1px` 细竖线分割
- [ ] 当前光标所在行呈现整行浅灰底色（浅色 `#f2f2f2`，灰蓝/深色 `rgba(255, 255, 255, 0.075)`）
- [ ] `#`–`######` 标题语法与标题文字呈紫罗兰高亮（浅色 `#8100c2`，灰蓝 `#d8b4fe` / 深色 `#cc7bf4`）
- [ ] 源码视图全文统一使用等宽字体（`12px`，行高 `22px`），与预览态衬线明确区分
- [ ] 源码态下的行内代码无背景芯片框
- [ ] 注释与 Markdown 格式化符号色彩柔和、层级清晰
