# sw-theme

个人收集与维护的跨软件主题仓库（Typora、Obsidian 等）。两套主题的 CSS 独立维护，公共字体统一放在顶层 `fonts/`，由安装脚本分发到各软件目录。

## 主题矩阵

| 软件 | 主题 | 变体 | 字体加载方式 | 安装入口 |
|---|---|---|---|---|
| Typora | [claude-like](typora/claude-like/) | 浅色 / Morandi 灰蓝 (`grey`) / 深色 (`dark`) | CSS `@font-face` + 相对路径 `./claude-like/fonts/` | `./scripts/install-typora.sh` |
| Obsidian | [claude-minimal](obsidian/claude-minimal/) | `Minimal` 主题上的 Claude 风格 CSS snippet（浅色 / 深色） | 系统字体，无 `@font-face` | `./scripts/install-obsidian.sh <VAULT_DIR>` |

## 目录结构

```text
sw-theme/
├── README.md
├── UPSTREAM.md                     # 上游来源、commit SHA、许可证、同步日期
├── LICENSES/                       # MIT、OFL、Anthropic 字体声明、Obsidian 上游声明
├── docs/
│   ├── ARCHITECTURE.md             # 架构设计与决策
│   └── palette.md                  # 两端色板 / 字体栈对照
├── fonts/                          # 字体唯一来源
│   ├── anthropic/                  # Serif / Sans / MonoWeb（Typora）/ MonoVariable（Obsidian）
│   └── noto-serif-sc/              # 9 字重 + 可变字体（Obsidian）
├── scripts/
│   ├── install-typora.sh
│   ├── install-obsidian.sh
│   └── lib/common.sh
├── typora/
│   └── claude-like/                # CSS、README、LICENSE、try.md、image/
│       └── claude-like/fonts/      # 过渡期保留的 Typora 字体副本
└── obsidian/
    └── claude-minimal/
        ├── Claude for Minimal.css
        ├── README.md
        └── assets/                 # 效果截图
```

## 安装

### Typora

```bash
# 安装到当前平台的 Typora 主题目录（macOS / Linux / Windows Git Bash）
./scripts/install-typora.sh

# 指定主题目录
./scripts/install-typora.sh "/path/to/Typora/themes"

# 只预览，不写入
./scripts/install-typora.sh --dry-run
```

脚本会复制三个 CSS 文件，并从顶层 `fonts/anthropic/` 复制 `AnthropicSerifWebText.ttf`、`AnthropicSansWebText.ttf`、`AnthropicMonoWeb.ttf` 到目标目录的 `claude-like/fonts/`。完成后重启 Typora，在主题菜单选择 `Claude-like` / `Claude-like Grey` / `Claude-like Dark`。目标目录默认值：

- macOS：`~/Library/Application Support/abnerworks.Typora/themes`
- Linux：`~/.config/Typora/themes`
- Windows（Git Bash）：`%APPDATA%/Typora/themes`

也支持用环境变量 `TYPORA_THEMES_DIR` 指定目录。过渡期内仍可沿用旧的手动方式：将三个 CSS 与整个 `claude-like/` 目录复制到 Typora 主题目录。

### Obsidian

```bash
# 复制 snippet 到 vault，并按提示选择是否安装系统字体
./scripts/install-obsidian.sh /path/to/YourVault

# 同时安装系统字体（macOS -> ~/Library/Fonts/，Linux -> ~/.local/share/fonts/claude-for-minimal/）
./scripts/install-obsidian.sh /path/to/YourVault --with-fonts

# 只复制 snippet / 只预览
./scripts/install-obsidian.sh /path/to/YourVault --no-fonts
./scripts/install-obsidian.sh /path/to/YourVault --dry-run
```

使用前提是 Obsidian 已安装并启用 `Minimal` 主题，推荐搭配 `Minimal Theme Settings`。脚本会把 `Claude for Minimal.css` 复制到 `VAULT/.obsidian/snippets/`；之后在 `Settings -> Appearance -> CSS snippets` 刷新并启用 `Claude for Minimal`，字体安装后完全重启 Obsidian。也可以设置 `OBSIDIAN_VAULT`，或在 vault 目录内直接运行脚本。Windows 下脚本不自动安装字体，会打印需要手动安装的字体列表；详细步骤见 [obsidian/claude-minimal/README.md](obsidian/claude-minimal/README.md)。

## 仓库体积与许可证

- `fonts/` 约 137MB（Noto Serif SC 9 个字重 + 可变字体占主要部分），加上两套主题的截图与过渡期字体副本，仓库工作区约 140MB+，首次 `git clone` 会较慢；这是决策 D2 已接受的取舍，后续如超限再考虑 Git LFS 或 Release 附件。
- Typora 主题采用 MIT 许可证；Noto Serif SC 采用 SIL OFL 1.1。Obsidian 上游缺少 LICENSE 文件，Anthropic 字体的再分发授权也不明确，本仓库仅作个人使用收录；公开发布前需先确认授权。完整记录见 [UPSTREAM.md](UPSTREAM.md) 与 [LICENSES/](LICENSES/README.md)。
