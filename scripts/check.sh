#!/usr/bin/env bash
# Validate shell scripts, CSS integrity, legacy token hygiene, installer output,
# and token alignment between DESIGN.md and Typora / Obsidian theme CSS files.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

cd "$REPO_ROOT"

echo "[check] 1/4 Shell script syntax (bash -n)"
for sh_file in scripts/*.sh scripts/lib/*.sh; do
  [ -f "$sh_file" ] || continue
  bash -n "$sh_file"
  echo "  ok: $sh_file"
done

echo "[check] 2/4 Installer smoke tests (temp directories)"
DRY_TYPORA="$TMP_DIR/dry-typora"
DRY_VAULT="$TMP_DIR/dry-vault"
mkdir -p "$DRY_TYPORA" "$DRY_VAULT/.obsidian"

./scripts/install-typora.sh --dry-run "$DRY_TYPORA" >/dev/null
./scripts/install-obsidian.sh --dry-run --no-fonts "$DRY_VAULT" >/dev/null
[ -z "$(find "$DRY_TYPORA" -mindepth 1 -maxdepth 1)" ] || { echo "FAIL: install-typora.sh --dry-run wrote files" >&2; exit 1; }
[ ! -e "$DRY_VAULT/.obsidian/snippets" ] || { echo "FAIL: install-obsidian.sh --dry-run wrote files" >&2; exit 1; }

MOCK_TYPORA="$TMP_DIR/typora-themes"
MOCK_VAULT="$TMP_DIR/obsidian-vault"
MOCK_XDG="$TMP_DIR/xdg-data"
mkdir -p "$MOCK_TYPORA" "$MOCK_VAULT/.obsidian" "$MOCK_XDG"

./scripts/install-typora.sh "$MOCK_TYPORA" >/dev/null
SW_THEME_PLATFORM=linux XDG_DATA_HOME="$MOCK_XDG" ./scripts/install-obsidian.sh "$MOCK_VAULT" --with-fonts >/dev/null 2>&1

for css in claude-like.css claude-like-grey.css claude-like-dark.css; do
  test -f "$MOCK_TYPORA/$css" || { echo "FAIL: missing installed $css" >&2; exit 1; }
done
test -f "$MOCK_TYPORA/claude-like/base.css" || { echo "FAIL: missing installed claude-like/base.css" >&2; exit 1; }
test -f "$MOCK_VAULT/.obsidian/snippets/Claude for Minimal.css" || { echo "FAIL: missing installed Obsidian snippet" >&2; exit 1; }
for font in AnthropicSerifWebText.ttf AnthropicSansWebText.ttf AnthropicMonoWeb.ttf; do
  test -f "$MOCK_XDG/fonts/claude-for-minimal/$font" || { echo "FAIL: missing installed Obsidian font $font" >&2; exit 1; }
done

typora_rerun="$(./scripts/install-typora.sh "$MOCK_TYPORA")"
case "$typora_rerun" in
  *"unchanged:"*) ;;
  *) echo "FAIL: install-typora.sh rerun was not idempotent" >&2; exit 1 ;;
esac
obsidian_rerun="$(./scripts/install-obsidian.sh "$MOCK_VAULT" --no-fonts)"
case "$obsidian_rerun" in
  *"unchanged:"*) ;;
  *) echo "FAIL: install-obsidian.sh rerun was not idempotent" >&2; exit 1 ;;
esac
./scripts/verify-obsidian-shots.sh --help >/dev/null
echo "  ok: Typora & Obsidian installers (dry-run, install, fonts, idempotency) passed"

echo "[check] 3/4 CSS syntax, forbidden legacy tokens & asset references"
echo "[check] 4/4 DESIGN.md token alignment"
python3 - "$REPO_ROOT" "$MOCK_TYPORA" <<'PY'
import pathlib
import re
import sys

repo = pathlib.Path(sys.argv[1])
mock_typora = pathlib.Path(sys.argv[2])
errors = []


def strip_comments(text: str) -> str:
    return re.sub(r"/\*.*?\*/", "", text, flags=re.S)


def norm_ws(value: str) -> str:
    return re.sub(r"\s+", " ", value.strip())


def norm_val(value: str) -> str:
    return norm_ws(value).lower()


def parse_css_vars_by_selector(css_text: str) -> dict[str, dict[str, str]]:
    """Extract custom properties for top-level selector blocks (sufficient for theme CSS)."""
    clean = strip_comments(css_text)
    clean = re.sub(r"@import\s+[^;]+;", "", clean)
    result: dict[str, dict[str, str]] = {}
    i, n = 0, len(clean)
    while i < n:
        brace = clean.find("{", i)
        if brace == -1:
            break
        selector = norm_ws(clean[i:brace])
        depth = 1
        j = brace + 1
        while j < n and depth > 0:
            if clean[j] == "{":
                depth += 1
            elif clean[j] == "}":
                depth -= 1
            j += 1
        if depth != 0:
            errors.append(f"Unbalanced brace near selector: {selector[:60]}")
            break
        body = clean[brace + 1 : j - 1]
        if "{" not in body:
            props = {}
            for m in re.finditer(r"(--[a-zA-Z0-9-]+)\s*:\s*([^;]+);", body):
                props[m.group(1)] = norm_ws(m.group(2))
            if props:
                result.setdefault(selector, {}).update(props)
        i = j
    return result


def get_block_vars(blocks: dict[str, dict[str, str]], token: str) -> dict[str, str]:
    merged: dict[str, str] = {}
    for sel, props in blocks.items():
        parts = [p.strip() for p in sel.split(",")]
        if token in parts:
            merged.update(props)
    return merged


def parse_md_table(md_text: str, heading_prefix: str) -> list[list[str]]:
    lines = md_text.splitlines()
    in_section = False
    rows: list[list[str]] = []
    for line in lines:
        if line.startswith(heading_prefix):
            in_section = True
            continue
        if in_section and re.match(r"^#{1,3}\s", line):
            break
        if in_section and line.strip().startswith("|"):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if all(re.fullmatch(r":?-{3,}:?", c) for c in cells):
                continue
            rows.append(cells)
    return rows


def backtick_values(cell: str) -> list[str]:
    return re.findall(r"`([^`]+)`", cell)


# 3a. Brace balance & forbidden legacy tokens across all CSS files
css_files = sorted(
    list((repo / "typora").rglob("*.css")) + list((repo / "obsidian").rglob("*.css"))
)
forbidden = [
    "d97757",
    "bc6a3a",
    "bf6243",
    "8a2424",
    "b14a40",
    "d59567",
    "c89478",
    "217, 119, 87",
    "oldstyle-nums",
    '"onum" 1',
]
for f in css_files:
    raw = f.read_text(encoding="utf-8")
    stripped = strip_comments(raw)
    o, c = stripped.count("{"), stripped.count("}")
    if o != c:
        errors.append(f"{f.relative_to(repo)}: unbalanced braces ({o} != {c})")
    lowered = raw.lower()
    for tok in forbidden:
        if tok in lowered:
            errors.append(f"{f.relative_to(repo)}: forbidden legacy token '{tok}'")

# 3b. Installed Typora @import and url(...) resolution
for entry in ["claude-like.css", "claude-like-grey.css", "claude-like-dark.css"]:
    entry_path = mock_typora / entry
    text = strip_comments(entry_path.read_text(encoding="utf-8"))
    imports = re.findall(r'@import\s+(?:url\(\s*)?["\']([^"\']+)["\']', text)
    if imports != ["./claude-like/base.css"]:
        errors.append(f"{entry}: expected @import './claude-like/base.css', got {imports}")
    for imp in imports:
        target = (entry_path.parent / imp).resolve()
        if not target.is_file():
            errors.append(f"{entry}: missing @import target {imp}")
        else:
            imp_text = strip_comments(target.read_text(encoding="utf-8"))
            for url_ref in re.findall(r'url\(\s*["\']?([^"\')]+)["\']?\s*\)', imp_text):
                if url_ref.startswith(("http://", "https://", "data:")):
                    continue
                asset = (target.parent / url_ref).resolve()
                if not asset.is_file() or asset.stat().st_size == 0:
                    errors.append(f"{target.name}: missing or empty asset '{url_ref}'")

# 4. DESIGN.md token alignment
design_md = (repo / "DESIGN.md").read_text(encoding="utf-8")

typora_base = get_block_vars(
    parse_css_vars_by_selector((repo / "typora/claude-like/base.css").read_text(encoding="utf-8")),
    ":root",
)
typora_light = {
    **typora_base,
    **get_block_vars(
        parse_css_vars_by_selector((repo / "typora/claude-like/claude-like.css").read_text(encoding="utf-8")),
        ":root",
    ),
}
typora_grey = {
    **typora_base,
    **get_block_vars(
        parse_css_vars_by_selector((repo / "typora/claude-like/claude-like-grey.css").read_text(encoding="utf-8")),
        ":root",
    ),
}
typora_dark = {
    **typora_base,
    **get_block_vars(
        parse_css_vars_by_selector((repo / "typora/claude-like/claude-like-dark.css").read_text(encoding="utf-8")),
        ":root",
    ),
}

obs_blocks = parse_css_vars_by_selector(
    (repo / "obsidian/claude-minimal/Claude for Minimal.css").read_text(encoding="utf-8")
)
obs_base = get_block_vars(obs_blocks, "body")
obs_light = {**obs_base, **get_block_vars(obs_blocks, "body.theme-light")}
obs_dark = {**obs_base, **get_block_vars(obs_blocks, "body.theme-dark")}


def resolve_var(mapping: dict[str, str], key: str, depth: int = 0) -> str | None:
    if depth > 5:
        return mapping.get(key)
    val = mapping.get(key)
    if val is None:
        return None
    m = re.fullmatch(r"var\(\s*(--[a-zA-Z0-9-]+)\s*\)", val)
    if m and m.group(1) in mapping:
        return resolve_var(mapping, m.group(1), depth + 1)
    return val


def expect_eq(label: str, actual: str | None, expected: str):
    if actual is None:
        errors.append(f"DESIGN.md drift [{label}]: missing CSS variable (expected '{expected}')")
    elif norm_val(actual) != norm_val(expected):
        errors.append(f"DESIGN.md drift [{label}]: actual '{actual}' != expected '{expected}'")


# 4a. Font stacks from Section 2.1
font_rows = parse_md_table(design_md, "### 2.1 字体栈")
for row in font_rows[1:]:
    if len(row) < 3:
        continue
    tokens = backtick_values(row[1])
    stack_vals = backtick_values(row[2])
    if len(tokens) != 2 or not stack_vals:
        errors.append(f"Could not parse DESIGN.md font row: {row}")
        continue
    ty_tok, ob_tok = tokens
    expected_stack = stack_vals[0]
    expect_eq(f"Typora {ty_tok}", resolve_var(typora_base, ty_tok), expected_stack)
    expect_eq(f"Obsidian {ob_tok}", resolve_var(obs_base, ob_tok), expected_stack)

# 4b. Light palette from Section 3.1
light_map = {
    "画布主背景": (typora_light, "--bg-color", obs_light, "--claude-bg"),
    "侧边栏底色": (typora_light, "--side-bar-bg-color", obs_light, "--claude-bg-alt"),
    "顶栏 / 工具栏底色": (typora_light, "--window-bg-color", obs_light, "--claude-chrome-bg"),
    "标题主色 / 强文字": (typora_light, "--heading-color", obs_light, "--claude-heading"),
    "正文主色": (typora_light, "--text-color", obs_light, "--claude-text"),
    "次要文字": (typora_light, "--control-text-color", obs_light, "--claude-muted"),
    "弱化文字": (None, None, obs_light, "--claude-faint"),
    "代码语言标签": (typora_light, "--code-lang-color", obs_light, "--claude-code-lang"),
    "细边框 / 分割线": (typora_light, "--border-color", obs_light, "--claude-border"),
    "强边框 / 表头底线": (typora_light, "--border-strong-color", obs_light, "--claude-border-strong"),
    "悬停底色": (typora_light, "--item-hover-bg-color", obs_light, "--claude-bg-hover"),
    "导航选中底色": (typora_light, "--nav-active-bg-color", obs_light, "--claude-nav-active"),
    "源码当前行高亮": (typora_light, "--source-active-line-bg", obs_light, "--claude-active-line"),
    "行内代码底色": (typora_light, "--inline-code-bg-color", obs_light, "--claude-inline-code-bg"),
    "引用左竖条": (typora_light, "--quote-border-color", obs_light, "--claude-quote-border"),
    "中性强调色": (typora_light, "--accent-color", obs_light, "--claude-accent"),
    "文本选区": (typora_light, "--select-text-bg-color", obs_light, "--claude-selection"),
    "链接下划线": (typora_light, "--link-underline-color", obs_light, "--claude-link-underline"),
    "表格行悬停": (typora_light, "--table-hover-color", obs_light, "--claude-table-hover"),
    "任务勾选框": (typora_light, "--checkbox-color", obs_light, "--claude-checkbox"),
    "Mermaid 节点底色": (typora_light, "--mermaid-node-bg", obs_light, "--claude-mermaid-node-bg"),
}
for row in parse_md_table(design_md, "### 3.1 浅色模式")[1:]:
    label, val_cell = row[0], row[1]
    if label not in light_map:
        continue
    expected = backtick_values(val_cell)[0]
    ty_src, ty_k, ob_src, ob_k = light_map[label]
    if ty_src and ty_k:
        expect_eq(f"Light Typora {ty_k}", ty_src.get(ty_k), expected)
    if ob_src and ob_k:
        expect_eq(f"Light Obsidian {ob_k}", ob_src.get(ob_k), expected)

# 4c. Grey & Dark palette from Section 3.2
variant_map = {
    "画布主背景": ("--bg-color", "--claude-bg"),
    "侧边栏背景": ("--side-bar-bg-color", "--claude-bg-alt"),
    "窗口 / 顶栏底色": ("--window-bg-color", "--claude-chrome-bg"),
    "标题主色": ("--heading-color", "--claude-heading"),
    "正文主色": ("--text-color", "--claude-text"),
    "次要文字": ("--control-text-color", "--claude-muted"),
    "细边框 / 分割线": ("--border-color", "--claude-border"),
    "中性强调色": ("--accent-color", "--claude-accent"),
    "导航选中底色": ("--nav-active-bg-color", "--claude-nav-active"),
    "行内代码底色": ("--inline-code-bg-color", "--claude-inline-code-bg"),
    "代码块背景": ("--code-bg-color", "--claude-code-bg"),
    "代码块边框": ("--code-border-color", "--claude-code-border"),
    "源码当前行高亮": ("--source-active-line-bg", "--claude-active-line"),
}
for row in parse_md_table(design_md, "### 3.2 灰蓝与深色变体")[1:]:
    label = row[0]
    if label not in variant_map:
        continue
    ty_k, ob_k = variant_map[label]
    expect_eq(f"Typora Grey {ty_k}", typora_grey.get(ty_k), backtick_values(row[1])[0])
    expect_eq(f"Typora Dark {ty_k}", typora_dark.get(ty_k), backtick_values(row[2])[0])
    expect_eq(f"Obsidian Dark {ob_k}", obs_dark.get(ob_k), backtick_values(row[3])[0])

# 4d. Syntax & source heading colors from Section 3.3 (Light | Grey | Dark)
syntax_rows = {r[0]: r for r in parse_md_table(design_md, "### 3.3 语法高亮与源码着色")[1:]}
syntax_tokens = [
    ("默认代码文字", "--code-text-color", "--claude-code-text"),
    ("标点 / 操作符 / 括号", "--code-punct-color", "--claude-code-punct"),
    ("注释 / Meta", "--code-muted-color", "--claude-code-muted"),
    ("源码态标题（`#`–`######`）", "--source-heading-color", "--claude-source-heading"),
    ("关键字 / CSS 单位", "--code-keyword-color", "--claude-code-keyword"),
    ("函数 / 命令 / 内建", "--code-function-color", "--claude-code-function"),
    ("字符串 / 正则 / Diff `+` / 链接文本 / YAML 值", "--code-string-color", "--claude-code-string"),
    ("数字 / 布尔 / 常量 / URL / 转义", "--code-number-color", "--claude-code-number"),
    ("类型 / 类名", "--code-type-color", "--claude-code-type"),
    ("参数", "--code-param-color", "--claude-code-param"),
    ("属性 / JSON 键 / YAML 键 / 标签", "--code-property-color", "--claude-code-property"),
    ("CSS 类选择器 / Diff `-`", "--code-selector-color", "--claude-code-selector"),
    ("源码行号槽", "--source-gutter-color", "--claude-source-gutter"),
]
for label, ty_k, ob_k in syntax_tokens:
    if label not in syntax_rows:
        errors.append(f"DESIGN.md missing syntax row: {label}")
        continue
    r = syntax_rows[label]
    light_c, grey_c, dark_c = backtick_values(r[1])[0], backtick_values(r[2])[0], backtick_values(r[3])[0]
    expect_eq(f"Light Typora {ty_k}", typora_light.get(ty_k), light_c)
    expect_eq(f"Light Obsidian {ob_k}", obs_light.get(ob_k), light_c)
    expect_eq(f"Grey Typora {ty_k}", typora_grey.get(ty_k), grey_c)
    expect_eq(f"Dark Typora {ty_k}", typora_dark.get(ty_k), dark_c)
    expect_eq(f"Dark Obsidian {ob_k}", obs_dark.get(ob_k), dark_c)

# 4e. Obsidian heading scale & radii spot check from Sections 2.2 & 4.2
for lvl, sz, lh in [
    ("1", "1.467em", "1.2"),
    ("2", "1.2em", "1.47"),
    ("3", "1.067em", "1.5"),
    ("4", "1.067em", "1.5"),
    ("5", "0.933em", "1.43"),
    ("6", "0.933em", "1.43"),
]:
    expect_eq(f"Obsidian --h{lvl}-size", obs_base.get(f"--h{lvl}-size"), sz)
    expect_eq(f"Obsidian --h{lvl}-weight", obs_base.get(f"--h{lvl}-weight"), "600")
    expect_eq(f"Obsidian --h{lvl}-line-height", obs_base.get(f"--h{lvl}-line-height"), lh)

for key, val in [("xs", "4px"), ("sm", "8px"), ("md", "12px"), ("lg", "12px")]:
    expect_eq(f"Obsidian --claude-radius-{key}", obs_base.get(f"--claude-radius-{key}"), val)

expect_eq("Obsidian --claude-content-line-height", obs_base.get("--claude-content-line-height"), "1.6")
expect_eq("Obsidian --hr-thickness", obs_base.get("--hr-thickness"), "1px")
expect_eq("Obsidian --h1-letter-spacing", obs_base.get("--h1-letter-spacing"), "0")
expect_eq("Obsidian Light --list-marker-color", obs_light.get("--list-marker-color"), "var(--claude-text)")
expect_eq("Obsidian Dark --list-marker-color", obs_dark.get("--list-marker-color"), "var(--claude-text)")

for label, css_path in [
    ("Typora base.css", repo / "typora/claude-like/base.css"),
    ("Obsidian snippet", repo / "obsidian/claude-minimal/Claude for Minimal.css"),
]:
    txt = css_path.read_text(encoding="utf-8")
    if "font-variant-ligatures: none" not in txt:
        errors.append(f"{label}: missing 'font-variant-ligatures: none' for code/pre")
    if '"Anthropic CJK Punctuation"' not in txt:
        errors.append(f"{label}: missing 'Anthropic CJK Punctuation' @font-face")
    if "list-style-type: decimal" not in txt:
        errors.append(f"{label}: missing nested ordered list decimal rule")

obs_txt = (repo / "obsidian/claude-minimal/Claude for Minimal.css").read_text(encoding="utf-8")
for needle, desc in [
    ("grid-template-columns: subgrid", "Properties subgrid alignment"),
    ("path.pele-marker", "Mermaid pele arrow marker override"),
    ("path:not(.pele-marker)", "Mermaid pele edge stroke override"),
]:
    if needle not in obs_txt:
        errors.append(f"Obsidian snippet: missing {desc} ('{needle}')")

ty_txt = (repo / "typora/claude-like/base.css").read_text(encoding="utf-8")
if "sup.md-footnote" not in ty_txt or "list-style-type: disc" not in ty_txt:
    errors.append("Typora base.css: missing sup.md-footnote reset or nested ul disc rule")

if errors:
    print("FAIL:", file=sys.stderr)
    for err in errors:
        print(f"  - {err}", file=sys.stderr)
    sys.exit(1)

print(f"  ok: {len(css_files)} CSS files balanced, 0 forbidden tokens, @import/fonts verified")
print("  ok: DESIGN.md tokens match Typora (light/grey/dark) and Obsidian (light/dark)")
PY

echo "[check] ALL CHECKS PASSED"
