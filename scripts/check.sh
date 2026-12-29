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
MOCK_TYPORA="$TMP_DIR/typora-themes"
MOCK_VAULT="$TMP_DIR/obsidian-vault"
mkdir -p "$MOCK_TYPORA" "$MOCK_VAULT/.obsidian"

./scripts/install-typora.sh "$MOCK_TYPORA" >/dev/null
./scripts/install-obsidian.sh "$MOCK_VAULT" --no-fonts >/dev/null

for css in claude-like.css claude-like-grey.css claude-like-dark.css; do
  test -f "$MOCK_TYPORA/$css" || { echo "FAIL: missing installed $css" >&2; exit 1; }
done
test -f "$MOCK_TYPORA/claude-like/base.css" || { echo "FAIL: missing installed claude-like/base.css" >&2; exit 1; }
test -f "$MOCK_VAULT/.obsidian/snippets/Claude for Minimal.css" || { echo "FAIL: missing installed Obsidian snippet" >&2; exit 1; }
echo "  ok: Typora & Obsidian installers produced expected outputs"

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
    "窗口 / 顶栏底色": (typora_light, "--window-bg-color", obs_light, "--claude-chrome-bg"),
    "标题主色 / 强文字": (typora_light, "--heading-color", obs_light, "--claude-heading"),
    "正文主色": (typora_light, "--text-color", obs_light, "--claude-text"),
    "弱化文字": (None, None, obs_light, "--claude-faint"),
    "代码语言标签": (typora_light, "--code-lang-color", obs_light, "--claude-code-lang"),
    "细边框 / 分割线": (typora_light, "--border-color", obs_light, "--claude-border"),
    "强边框": (typora_light, "--border-strong-color", obs_light, "--claude-border-strong"),
    "悬停底色": (typora_light, "--item-hover-bg-color", obs_light, "--claude-bg-hover"),
    "导航选中底色": (typora_light, "--nav-active-bg-color", obs_light, "--claude-nav-active"),
    "源码当前行高亮": (typora_light, "--source-active-line-bg", obs_light, "--claude-active-line"),
    "行内代码底色": (typora_light, "--inline-code-bg-color", obs_light, "--claude-inline-code-bg"),
    "中性强调色": (typora_light, "--accent-color", obs_light, "--claude-accent"),
    "文本选区": (typora_light, "--select-text-bg-color", obs_light, "--claude-selection"),
    "链接下划线": (typora_light, "--link-underline-color", obs_light, "--claude-link-underline"),
    "表格行悬停": (typora_light, "--table-hover-color", obs_light, "--claude-table-hover"),
}
for row in parse_md_table(design_md, "### 3.1 浅色模式")[1:]:
    label, val_cell = row[0], row[1]
    if label == "次要文字":
        vals = backtick_values(val_cell)
        if len(vals) >= 2:
            expect_eq("Light Obsidian 次要文字", obs_light.get("--claude-muted"), vals[0])
            expect_eq("Light Typora 次要文字", typora_light.get("--control-text-color"), vals[1])
        continue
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

# 4d. Syntax & source heading colors from Section 3.3
syntax_rows = {r[0]: r for r in parse_md_table(design_md, "### 3.3 语法高亮与源码标题色")[1:]}
if "源码态标题（`#`–`######`）" in syntax_rows:
    r = syntax_rows["源码态标题（`#`–`######`）"]
    light_c, dark_c = backtick_values(r[1])[0], backtick_values(r[2])[0]
    expect_eq("Light Typora --source-heading-color", typora_light.get("--source-heading-color"), light_c)
    expect_eq("Light Obsidian --claude-source-heading", obs_light.get("--claude-source-heading"), light_c)
    expect_eq("Grey Typora --source-heading-color", typora_grey.get("--source-heading-color"), dark_c)
    expect_eq("Dark Typora --source-heading-color", typora_dark.get("--source-heading-color"), dark_c)
    expect_eq("Dark Obsidian --claude-source-heading", obs_dark.get("--claude-source-heading"), dark_c)

if "源码行号槽" in syntax_rows:
    r = syntax_rows["源码行号槽"]
    light_c = backtick_values(r[1])[0]
    g_c, d_c, o_c = backtick_values(r[2])
    expect_eq("Light Typora --source-gutter-color", typora_light.get("--source-gutter-color"), light_c)
    expect_eq("Light Obsidian --claude-source-gutter", obs_light.get("--claude-source-gutter"), light_c)
    expect_eq("Grey Typora --source-gutter-color", typora_grey.get("--source-gutter-color"), g_c)
    expect_eq("Dark Typora --source-gutter-color", typora_dark.get("--source-gutter-color"), d_c)
    expect_eq("Dark Obsidian --claude-source-gutter", obs_dark.get("--claude-source-gutter"), o_c)

if "注释 / Meta" in syntax_rows:
    r = syntax_rows["注释 / Meta"]
    light_c = backtick_values(r[1])[0]
    g_c, d_c, o_c = backtick_values(r[2])
    expect_eq("Light Typora --code-muted-color", typora_light.get("--code-muted-color"), light_c)
    expect_eq("Light Obsidian --claude-code-muted", obs_light.get("--claude-code-muted"), light_c)
    expect_eq("Grey Typora --code-muted-color", typora_grey.get("--code-muted-color"), g_c)
    expect_eq("Dark Typora --code-muted-color", typora_dark.get("--code-muted-color"), d_c)
    expect_eq("Dark Obsidian --claude-code-muted", obs_dark.get("--claude-code-muted"), o_c)

if "命令 / 关键字 / 内建 / 数字 / 标签" in syntax_rows:
    r = syntax_rows["命令 / 关键字 / 内建 / 数字 / 标签"]
    light_c, dark_c = backtick_values(r[1])[0], backtick_values(r[2])[0]
    for name, src in [("Light Typora", typora_light), ("Grey Typora", typora_grey), ("Dark Typora", typora_dark)]:
        exp = light_c if name.startswith("Light") else dark_c
        for k in ("--code-keyword-color", "--code-number-color", "--code-symbol-color"):
            expect_eq(f"{name} {k}", src.get(k), exp)
    for name, src in [("Light Obsidian", obs_light), ("Dark Obsidian", obs_dark)]:
        exp = light_c if name.startswith("Light") else dark_c
        for k in ("--claude-code-keyword", "--claude-code-number", "--claude-code-symbol"):
            expect_eq(f"{name} {k}", src.get(k), exp)

if "字符串 / 正则 / 字符" in syntax_rows:
    r = syntax_rows["字符串 / 正则 / 字符"]
    light_c, dark_c = backtick_values(r[1])[0], backtick_values(r[2])[0]
    expect_eq("Light Typora --code-string-color", typora_light.get("--code-string-color"), light_c)
    expect_eq("Grey Typora --code-string-color", typora_grey.get("--code-string-color"), dark_c)
    expect_eq("Dark Typora --code-string-color", typora_dark.get("--code-string-color"), dark_c)
    expect_eq("Light Obsidian --claude-code-string", obs_light.get("--claude-code-string"), light_c)
    expect_eq("Dark Obsidian --claude-code-string", obs_dark.get("--claude-code-string"), dark_c)

# 4e. Obsidian heading scale & radii spot check from Sections 2.2 & 4.2
for lvl, sz, lh in [
    ("1", "1.52em", "1.28"),
    ("2", "1.24em", "1.34"),
    ("3", "1.12em", "1.38"),
    ("4", "1.04em", "1.42"),
]:
    expect_eq(f"Obsidian --h{lvl}-size", obs_base.get(f"--h{lvl}-size"), sz)
    expect_eq(f"Obsidian --h{lvl}-weight", obs_base.get(f"--h{lvl}-weight"), "600")
    expect_eq(f"Obsidian --h{lvl}-line-height", obs_base.get(f"--h{lvl}-line-height"), lh)

for key, val in [("xs", "5px"), ("sm", "7px"), ("md", "10px"), ("lg", "12px")]:
    expect_eq(f"Obsidian --claude-radius-{key}", obs_base.get(f"--claude-radius-{key}"), val)

expect_eq("Obsidian --claude-content-line-height", obs_base.get("--claude-content-line-height"), "1.68")

if errors:
    print("FAIL:", file=sys.stderr)
    for err in errors:
        print(f"  - {err}", file=sys.stderr)
    sys.exit(1)

print(f"  ok: {len(css_files)} CSS files balanced, 0 forbidden tokens, @import/fonts verified")
print("  ok: DESIGN.md tokens match Typora (light/grey/dark) and Obsidian (light/dark)")
PY

echo "[check] ALL CHECKS PASSED"
