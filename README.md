# sw-theme

个人 Typora / Obsidian 主题安装源，包含两套主题样式、所需字体与安装脚本。

## 效果对比

同一份 [SHOWCASE.md](SHOWCASE.md) 在浅色模式下的三端渲染，截取第 1–2 节（H1–H6 标题梯度与中英数混排段落）。点击缩略图可查看原尺寸裁切图。

| Claude 官网原生（视觉基准） | Typora · Claude-like | Obsidian · Claude for Minimal |
| :---: | :---: | :---: |
| [![Claude 官网原生渲染：H1–H6 标题梯度与中英数混排段落](docs/assets/compare-claude-native.png)](docs/assets/compare-claude-native.png) | [![Typora Claude-like 浅色渲染：H1–H6 标题梯度与中英数混排段落](docs/assets/compare-typora.png)](docs/assets/compare-typora.png) | [![Obsidian Claude for Minimal 浅色渲染：H1–H6 标题梯度与中英数混排段落](docs/assets/compare-obsidian.png)](docs/assets/compare-obsidian.png) |
| [完整长图](docs/assets/claude-native-style.png) | [完整长图](docs/assets/typora-claude-theme.png) | [完整长图](docs/assets/obsidian-claude-theme.png) |

## 目录结构

```text
sw-theme/
├── DESIGN.md                       # 公共视觉设计规范（色彩、字体、间距、组件、源码态）
├── SHOWCASE.md                     # 全标签排版基准测试文档（供 Typora / Obsidian 对比主题）
├── fonts/                          # 顶层字体，供安装脚本分发
├── scripts/                        # 安装与校验脚本
├── typora/claude-like/             # base.css 公共样式 + 浅色 / 灰蓝 grey / 深色 dark 变量入口
└── obsidian/claude-minimal/        # Claude for Minimal.css
```

## Typora

```bash
# 安装到当前平台的 Typora 主题目录
./scripts/install-typora.sh

# 指定主题目录，或只预览不写入
./scripts/install-typora.sh "/path/to/Typora/themes"
./scripts/install-typora.sh --dry-run
```

脚本会复制三套主题入口 CSS、公共 `base.css` 和所需字体到目标目录；重启 Typora 后，在主题菜单选择 `Claude-like`、`Claude-like Grey` 或 `Claude-like Dark`。macOS 默认主题目录是 `~/Library/Application Support/abnerworks.Typora/themes`，可用环境变量 `TYPORA_THEMES_DIR` 覆盖。字体统一由脚本从顶层 `fonts/anthropic/` 安装。

## Obsidian

先在 Obsidian 中安装并启用 `Minimal` 主题，推荐搭配 `Minimal Theme Settings`。

```bash
# 复制 snippet 并安装系统字体
./scripts/install-obsidian.sh /path/to/YourVault --with-fonts

# 只复制 snippet，或只预览不写入
./scripts/install-obsidian.sh /path/to/YourVault --no-fonts
./scripts/install-obsidian.sh /path/to/YourVault --dry-run
```

脚本会把 `Claude for Minimal.css` 复制到 vault 的 `.obsidian/snippets/`。传入 `--with-fonts` 时仅安装 `fonts/anthropic/` 下的 3 个字体（`AnthropicSerifWebText.ttf`、`AnthropicSansWebText.ttf`、`AnthropicMonoWeb.ttf`），中文正文在 macOS 下直接使用系统预装 `Songti SC`。随后在 `Settings -> Appearance -> CSS snippets` 刷新并启用 `Claude for Minimal`；安装字体后需完全重启 Obsidian。省略 vault 路径时，脚本会读取 `OBSIDIAN_VAULT` 或在当前 vault 目录内自动探测；未指定 `--with-fonts` 或 `--no-fonts` 时会交互询问。Windows 下脚本不自动安装字体，会打印需要手动安装的字体列表。

## 校验

```bash
./scripts/check.sh

# 按需在运行中的 Obsidian 里截取 Light / Dark 预览与源码对比图（--public 会裁剪侧栏与状态栏）
./scripts/verify-obsidian-shots.sh --public --out /tmp/sw-theme-shots
```

> **截图脚本前提**：`./scripts/verify-obsidian-shots.sh` 依赖本机已运行 Obsidian 且在设置中启用 `Obsidian CLI`（`obsidian` 命令在 `PATH` 中）。脚本会临时复制 `SHOWCASE.md` 到目标 Vault 并在退出时自动删除与恢复原明暗模式；传入 `--public` 时在 macOS 上通过 Swift `AppKit` 裁剪侧边栏、顶栏与状态栏以脱敏（未安装 Swift 时回退为直接输出原图并打印告警）。

脚本会执行 shell 语法检查、临时目录安装冒烟测试、CSS 大括号与禁用旧 token 扫描、`@import` 与字体资源路径验证，以及 `DESIGN.md` 与 Typora / Obsidian CSS 变量的自动对齐校验。GitHub Actions（`.github/workflows/check.yml`）在每次 `push` 与 `pull_request` 时会自动运行同一套校验。
