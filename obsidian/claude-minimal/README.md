# Claude for Minimal / Obsidian

## 0. 效果展示

![image-20260517171759434](assets/image-20260517171759434.png)

![image-20260517171803205](assets/image-20260517171803205.png)



![image-20260517164839819](assets/image-20260517164839819.png)

## 1. 这是什么？

`Claude for Minimal / Obsidian` 是一个为 Obsidian `Minimal` 主题设计的 Claude 风格外观方案。它的目标不是替换你的 Obsidian 工作流，而是在保留 `Minimal` 和 `Minimal Theme Settings` 使用体验的前提下，为 Obsidian 叠加一套更温润、克制、适合长时间写作和阅读的 Claude 风格界面。

这个项目推荐以 **CSS snippet** 的方式使用：继续把 Obsidian 当前主题设为 `Minimal`，再启用 `Claude for Minimal.css`。这样 Minimal 的布局、行宽、折叠、文件列表、插件兼容性和 Minimal Theme Settings 配置仍然保留，只叠加 Claude 风格的颜色、字体、控件和 Markdown 样式。

它主要实现这些效果：

- 使用 Claude 主题的浅色/深色配色、强调色、面板色、边框、圆角和阴影。
- 为 Obsidian 的侧边栏、标签页、按钮、菜单、弹窗、搜索建议、属性区做 Claude 风格适配。
- 为标题、正文、行内代码、代码块、引用、表格、callout、链接、高亮、下划线等 Markdown 元素做风格统一。
- 使用 Claude 风格字体链：`Anthropic Serif Web Text`、`Anthropic Mono Variable`、`Noto Serif SC`，并为中文保留稳定的衬线回退。
- 标题、笔记名和大纲保留 `Anthropic Serif Web Text` 的 oldstyle 数字效果，数字会呈现自然的高低变化。
- 代码块和行内代码使用 `Anthropic Mono Variable`，同时为中文内容提供 `Noto Serif SC` 回退。
- 优化笔记属性、引用、列表、表格、悬浮预览、右侧边栏顶部标签栏等 Obsidian 细节。
- 保留 Obsidian / Minimal 的原有编辑体验，不隐藏粗体、斜体、行内代码、高亮、下划线等 Markdown 标记。
- 保留 Obsidian 的按钮、侧边栏控制、源码/阅读切换能力和正文区域横向滚动条。

本项目不会引入会影响 Obsidian 使用体验的隐藏规则，不隐藏 Markdown 符号、按钮、侧边栏控件和正文区域水平滚动条。唯一主动隐藏的是右侧边栏顶部标签栏误触发的细滚动条，因为它会挤压图标位置。

本仓库只保留推荐使用的 `Claude for Minimal.css`（CSS snippet）；上游的 `Claude Minimal/` 主题包装版未迁入，安装与更新都只需替换这一个文件。

> 迁移说明：本目录迁移自 [zihaveaDream/obsidian-claude-minimal](https://github.com/zihaveaDream/obsidian-claude-minimal)（commit `c64020c`），CSS 未做改动，仅调整了 README 中的字体路径与安装说明。两份上游来源与许可证状态见仓库根目录的 [UPSTREAM.md](../../UPSTREAM.md) 和 [LICENSES/](../../LICENSES/)。
>
> 字体授权提醒：上游仓库没有 LICENSE 文件，Anthropic 字体的再分发授权也不明确。本仓库仅为个人使用收录，公开发布或再分发前需先确认授权。

## 2. 如何从 0 到 1 配置？

下面以一个全新的 Obsidian vault 为例。

### 2.1 安装 Minimal

1. 打开 Obsidian。
2. 进入 `Settings -> Appearance -> Themes`。
3. 点击 `Manage`。
4. 搜索并安装 `Minimal`。
5. 将当前主题切换为 `Minimal`。

### 2.2 安装 Minimal Theme Settings

1. 进入 `Settings -> Community plugins`。
2. 关闭安全模式或允许社区插件。
3. 点击 `Browse`。
4. 搜索并安装 `Minimal Theme Settings`。
5. 启用插件。

推荐设置：

- `Line height`: `1.5`
- `Line width`: `40`
- `Wide line width`: `50`
- `Max width`: `88`
- `Normal text`: `17`
- `Readable line length`: 按你的习惯开启或关闭

这些不是强制项，只是更接近当前适配时的视觉基准。

### 2.3 安装字体

本仓库的字体统一放在顶层 `fonts/`（相对当前 README 为 `../../fonts/`）：

```text
../../fonts/
├── anthropic/
│   ├── AnthropicSerifWebText.ttf
│   ├── AnthropicSansWebText.ttf
│   └── AnthropicMonoVariable.ttf
└── noto-serif-sc/
    ├── NotoSerifSC-VariableFont_wght.ttf
    ├── NotoSerifSC-ExtraLight.ttf
    ├── NotoSerifSC-Light.ttf
    ├── NotoSerifSC-Regular.ttf
    ├── NotoSerifSC-Medium.ttf
    ├── NotoSerifSC-SemiBold.ttf
    ├── NotoSerifSC-Bold.ttf
    ├── NotoSerifSC-ExtraBold.ttf
    └── NotoSerifSC-Black.ttf
```

字体对应关系：

- `AnthropicSerifWebText.ttf` -> `Anthropic Serif Web Text`
- `AnthropicSansWebText.ttf` -> `Anthropic Sans Web Text`
- `AnthropicMonoVariable.ttf` -> `Anthropic Mono Variable`
- `NotoSerifSC-*.ttf` -> `Noto Serif SC`

`fonts/anthropic/AnthropicMonoWeb.ttf` 是 Typora 主题使用的另一份等宽字体，Obsidian 不需要安装。

也可以直接用仓库脚本安装字体（macOS / Linux）：

```bash
./scripts/install-obsidian.sh /path/to/YourVault --with-fonts
```

macOS：

1. 打开 `../../fonts/anthropic/`，全选字体文件并安装。
2. 打开 `../../fonts/noto-serif-sc/`，全选字体文件并安装。
3. 完全退出并重新打开 Obsidian。

Windows：

1. 打开 `../../fonts/anthropic/`，全选字体文件，右键安装。
2. 打开 `../../fonts/noto-serif-sc/`，全选字体文件，右键安装。
3. 如果有权限，建议选择“为所有用户安装”。
4. 完全退出并重新打开 Obsidian。

Linux：

1. 将 `../../fonts/anthropic/` 与 `../../fonts/noto-serif-sc/` 中的字体复制到 `~/.local/share/fonts/claude-for-minimal/`。
2. 执行：

```bash
fc-cache -f -v
```

3. 完全退出并重新打开 Obsidian。

### 2.4 配置 Obsidian 字体

进入 `Settings -> Appearance -> Fonts`，按下面顺序配置。

Interface font：

```text
Anthropic Serif Web Text, Georgia, Times New Roman, Noto Serif SC
```

Text font：

```text
Anthropic Serif Web Text, Georgia, Times New Roman, Noto Serif SC
```

Monospace font：

```text
Anthropic Mono Variable, Noto Serif SC, JetBrains Mono, Source Code Pro, monospace
```

顺序很重要。正文和界面字体建议都使用同一条衬线链，让 Obsidian 的界面、笔记正文、标题和文件列表保持一致。不要把 `system-ui` 放在 `Noto Serif SC` 前面，否则中文会优先落到系统黑体，视觉会和正文的衬线风格不一致。

本项目的 CSS snippet 会继续对编辑区、阅读区、标题、笔记名、大纲、文件列表和代码区域追加字体约束，避免 Minimal 或 Obsidian 的变量链让中文字体回退到系统默认字体。

关于数字样式：

- 标题、笔记名和大纲使用 `oldstyle-nums`。
- 这意味着 `1`、`2`、`6` 和 `3`、`4`、`5` 的视觉高度可能不同。
- 这是字体本身的设计效果，不是错位 bug。
- 如果你更喜欢所有数字齐线，可以在 CSS 中把 `--claude-heading-numeric-variant` 改为 `lining-nums proportional-nums`，并把 `--claude-heading-font-features` 改为 `"lnum" 1, "onum" 0`。

### 2.5 安装推荐方案：CSS snippet

这是最推荐的安装方式。

1. 找到你的 vault 目录。
2. 进入：

```text
.obsidian/snippets/
```

如果没有 `snippets` 文件夹，可以手动新建。

3. 将项目根目录下的文件复制进去：

```text
obsidian/claude-minimal/Claude for Minimal.css
```

目标路径应类似：

```text
YourVault/.obsidian/snippets/Claude for Minimal.css
```

4. 回到 Obsidian。
5. 进入 `Settings -> Appearance -> CSS snippets`。
6. 点击刷新按钮。
7. 启用 `Claude for Minimal`。
8. 确认当前主题仍然是 `Minimal`。

如果 Obsidian 已经打开很久，建议执行一次 `Reload app`，或完全退出后重新打开。

> 也可以使用仓库脚本：`./scripts/install-obsidian.sh /path/to/YourVault` 会拷贝 snippet；加上 `--with-fonts` 会同时安装字体（详见脚本 `--help`）。

### 2.6 检查是否生效

生效后你应该看到：

- 英文标题和正文接近 Claude Serif 的观感。
- 中文正文使用 `Noto Serif SC`，而不是系统黑体。
- 标题、笔记名、大纲里的数字保留 oldstyle 高低变化。
- UI 控件有 Claude 风格的暖白背景、柔和边框和橙色强调色。
- 行内代码和代码块使用 Anthropic Mono 风格。
- 引用竖条更接近粗实的阅读样式，列表在引用内不会被推得过远。
- 悬浮预览不会出现白底白字或左侧边框被截断的问题。
- 右侧边栏顶部不会出现挤压图标的细滚动条。
- Markdown 源码标记、侧边栏控件和正文区域横向滚动条仍然可用。

如果中文字体没有变化，优先检查：

1. `Noto Serif SC` 是否真的安装成功。
2. Obsidian 是否已经完全重启。
3. 字体顺序里是否没有把 `system-ui` 放在 `Noto Serif SC` 前面。
4. `Claude for Minimal` snippet 是否启用。

如果标题里的数字看起来有高低变化，这是当前主题的预期效果。它来自 `Anthropic Serif Web Text` 的 oldstyle 数字特性。

如果你希望界面更接近 Claude 官网的无衬线 UI，可以只把 Interface font 改成：

```text
Anthropic Sans Web Text, system-ui, Noto Serif SC
```

但这样界面中的中文会回退到系统黑体，更像原生 macOS / Windows UI，不再和笔记正文完全一致。

### 2.7 文件结构

```text
sw-theme/
├── obsidian/claude-minimal/
│   ├── Claude for Minimal.css
│   ├── README.md
│   └── assets/
├── fonts/                # 顶层字体唯一来源
│   ├── anthropic/
│   └── noto-serif-sc/
└── scripts/
    └── install-obsidian.sh
```

### 2.8 更新主题

如果你只使用 snippet，更新时替换：

```text
YourVault/.obsidian/snippets/Claude for Minimal.css
```

建议更新后重启 Obsidian。

## 🙏 致谢

感谢 [linuxdo](https://linux.do/) 社区的交流、分享与反馈，让项目的迭代更高效。
感谢 [zihaveaDream](https://github.com/zihaveaDream/obsidian-claude-minimal) 创作并维护上游主题。
