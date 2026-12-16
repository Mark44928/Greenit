#!/data/data/com.termux/files/usr/bin/env python3
"""Render every Greenit artifact from palette.json.

Contract: running this script must leave `git diff` empty — generated
output is byte-identical to the committed files. That is the proof the
templates faithfully reproduce the theme family (dark + light variants).
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
PALETTE = ROOT / "palette.json"
TEMPLATES = ROOT / "templates"

TAG_RE = re.compile(r"\{\{(#variant|#if|#else|/variant|/if)\b([^}]*)\}\}")
INTERP_RE = re.compile(r"\$\{([^}]+)\}")
# Anything that looks like a control tag but is not one (e.g. a typo like
# {{else}} instead of {{#else}}) must abort the build instead of leaking
# verbatim into the rendered artifact.
SUSPECT_TAG_RE = re.compile(r"\{\{[^{}]*\}\}")

def _ansi256_cube(n):
    return (0, 95, 135, 175, 215, 255)[n]


def _ansi256_gray(n):
    return 8 + n * 10


def _ansi256_colors():
    colors = []
    # 0-15: standard ANSI
    for i in range(16):
        r = (i & 1) and 255 or 0
        g = (i & 2) and 255 or 0
        b = (i & 4) and 255 or 0
        colors.append((r, g, b))
    # 16-231: 6x6x6 color cube
    for r in range(6):
        for g in range(6):
            for b in range(6):
                colors.append((_ansi256_cube(r), _ansi256_cube(g), _ansi256_cube(b)))
    # 232-255: grayscale
    for i in range(24):
        colors.append((_ansi256_gray(i), _ansi256_gray(i), _ansi256_gray(i)))
    return colors


_ANSI256 = _ansi256_colors()

def _hex_rgb(h):
    h = h.lstrip("#")
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


def _luminance(h):
    out = []
    for c in _hex_rgb(h):
        c = c / 255
        out.append(c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4)
    r, g, b = out
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def _contrast(a, b):
    l1, l2 = _luminance(a), _luminance(b)
    if l1 < l2:
        l1, l2 = l2, l1
    return (l1 + 0.05) / (l2 + 0.05)


_HEX_RE = re.compile(r"^#[0-9A-Fa-f]{6}$")


def validate_palettes(palettes):
    """Fail loud on malformed or unreadable palettes (v1.2.0+ contract).

    Every color must be #RRGGBB; every text-bearing pair must meet WCAG AA
    (>= 4.5:1 vs the variant background; selection pairs vs their own
    background). ansi[0] is exempt: it is a background slot, not text.
    """
    for vname, v in palettes.items():
        term, ed, acc, ansi = v["terminal"], v["editor"], v["accents"], v["ansi"]
        if len(ansi) != 16:
            raise ValueError(f"{vname}: ansi must have 16 entries, got {len(ansi)}")
        flat = {**term, **ed, **acc, **{f"ansi[{i}]": c for i, c in enumerate(ansi)}}
        for key, val in flat.items():
            if not _HEX_RE.match(str(val)):
                raise ValueError(f"{vname}.{key}: not #RRGGBB: {val!r}")
        bg = term["background"]
        pairs = [(k, flat[k]) for k in
                 ("foreground", "url_color", "comment", "primary", "secondary",
                  "yellow", "rose", "cyan", "error")]
        pairs += [(f"ansi[{i}]", ansi[i]) for i in range(1, 16)]
        for key, val in pairs:
            ratio = _contrast(val, bg)
            if ratio < 4.5:
                raise ValueError(
                    f"{vname}.{key} {val} vs background {bg}: {ratio:.2f}:1 < WCAG AA 4.5:1")
        sel = _contrast(term["selection_foreground"], term["selection_background"])
        if sel < 4.5:
            raise ValueError(
                f"{vname}.selection {term['selection_foreground']} on "
                f"{term['selection_background']}: {sel:.2f}:1 < WCAG AA 4.5:1")
        # accent backgrounds carry editor.bg text in several artifacts
        # (status lines, tab highlights): they must stay readable too.
        for key in ("primary", "secondary", "yellow", "cyan"):
            ratio = _contrast(ed["bg"], acc[key])
            if ratio < 3.0:
                raise ValueError(
                    f"{vname}.accents.{key} bg text: {ratio:.2f}:1 < 3:1 minimum")



def ansi256(h):
    h = h.lstrip("#")
    r, g, b = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    best, best_d = 0, None
    for i, (cr, cg, cb) in enumerate(_ANSI256):
        d = (r - cr) ** 2 + (g - cg) ** 2 + (b - cb) ** 2
        if best_d is None or d < best_d:
            best, best_d = i, d
    return str(best)


def rgb(h):
    h = h.lstrip("#")
    return f"{int(h[0:2], 16)},{int(h[2:4], 16)},{int(h[4:6], 16)}"


def rgb3(h):
    h = h.lstrip("#")
    return f"#{h[0]}{h[2]}{h[4]}"


FUNCS = {
    "rgb_r": lambda h: f"{int(h[1:3], 16) / 255:.3f}",
    "rgb_g": lambda h: f"{int(h[3:5], 16) / 255:.3f}",
    "rgb_b": lambda h: f"{int(h[5:7], 16) / 255:.3f}",
    "ansi256": ansi256,
    "rgb": rgb,
    "rgb3": rgb3,
    "nohash": lambda h: h.lstrip("#"),  # INI-style configs want bare hex
}


def resolve(ctx, expr):
    expr = expr.strip()
    m = re.match(r"^([a-zA-Z_][a-zA-Z0-9_]*):(.+)$", expr)
    if m:
        name, arg = m.group(1), m.group(2)
        if name not in FUNCS:
            raise KeyError(f"unknown template function ${name}:{arg}")
        return FUNCS[name](resolve(ctx, arg))
    cur = ctx
    for part in expr.split("."):
        m = re.match(r"^([^\[]+)\[(\d+)\]$", part)
        if m:
            key, index = m.group(1), int(m.group(2))
            cur = cur[key]
            cur = cur[index]
        elif isinstance(cur, dict) and part in cur:
            cur = cur[part]
        else:
            raise KeyError(f"undefined palette key ${{{expr}}}")
    return cur


def truthy(cond, ctx):
    cond = cond.strip()
    neg = cond.startswith("not ")
    if neg:
        cond = cond[4:].strip()
    if cond == "is_light":
        val = bool(ctx.get("is_light"))
    else:
        m = re.match(r'^variant\s*==\s*["\']([^"\']*)["\']$', cond)
        if not m:
            raise KeyError(f"unknown template condition {{#{cond}}}")
        val = ctx.get("variant") == m.group(1)
    return not val if neg else val


CLOSE_LEN = {"/variant": len("{{/variant}}"), "/if": len("{{/if}}")}
def find_end(text, start, close_tag):
    """Return (start of close_tag, match of the depth-0 {{#else}} or None).

    The else match is the full {{#else}} tag so callers can slice on both
    sides of it — slicing on m.end() alone would leak the tag into the
    if-branch body.
    """
    open_name = close_tag[1:]
    depth = 0
    else_tag = None
    i = start
    while True:
        m = TAG_RE.search(text, i)
        if not m:
            raise RuntimeError(f"unclosed {{#{open_name}}} section")
        tag = m.group(1)
        i = m.end()
        if tag == f"#{open_name}":
            depth += 1
        elif tag == close_tag and depth == 0:
            return m.start(), else_tag
        elif tag == f"/{open_name}":
            depth -= 1
        elif tag == "#else" and depth == 0 and open_name == "if":
            else_tag = m


def render(text, ctx):
    out = []
    i = 0
    while True:
        m = TAG_RE.search(text, i)
        if not m:
            out.append(text[i:])
            break
        out.append(text[i:m.start()])
        tag, args = m.group(1), m.group(2).strip()
        if tag in ("/variant", "/if"):
            raise RuntimeError(f"unmatched closing tag {{{{{tag}}}}}")
        if tag == "#else":
            raise RuntimeError("stray {{#else}} outside {{#if}}")
        if tag == "#variant":
            end, _ = find_end(text, m.end(), "/variant")
            v = args
            variants = ctx["variants"]
            if v not in variants:
                raise KeyError(f"unknown variant {v}")
            ic = dict(ctx)
            ic["P"] = variants[v]
            ic["variant"] = v
            ic["is_light"] = v == "light"
            out.append(render(text[m.end():end], ic))
            i = end + CLOSE_LEN["/variant"]
        elif tag == "#if":
            end, else_tag = find_end(text, m.end(), "/if")
            if truthy(args, ctx):
                inner = text[m.end(): else_tag.start() if else_tag else end]
                out.append(render(inner, ctx))
            elif else_tag:
                out.append(render(text[else_tag.end():end], ctx))
            i = end + CLOSE_LEN["/if"]
    text = "".join(out)
    m = SUSPECT_TAG_RE.search(text)
    if m:
        raise RuntimeError(
            f"unrecognized template tag {m.group(0)!r} — valid control tags "
            "are {{#variant V}}, {{#if COND}}, {{#else}}, {{/if}}, {{/variant}}"
        )
    return INTERP_RE.sub(lambda m: str(resolve(ctx, m.group(1))), text)


# template -> (output path, variant | None for both-variant template)
BUILDS = [
    ("termux.properties.tmpl", "termux/greenit-dark.properties", "dark"),
    ("termux.properties.tmpl", "termux/greenit-light.properties", "light"),
    ("kitty.conf.tmpl", "extras/kitty.conf", "dark"),
    ("kitty.conf.tmpl", "extras/kitty-light.conf", "light"),
    ("alacritty.toml.tmpl", "extras/alacritty.toml", "dark"),
    ("alacritty.toml.tmpl", "extras/alacritty-light.toml", "light"),
    ("ghostty.tmpl", "extras/ghostty", "dark"),
    ("ghostty.tmpl", "extras/ghostty-light", "light"),
    ("wezterm.lua.tmpl", "extras/wezterm.lua", None),
    ("windows-terminal.json.tmpl", "extras/windows-terminal.json", "dark"),
    ("windows-terminal.json.tmpl", "extras/windows-terminal-light.json", "light"),
    ("greenit.itermcolors.tmpl", "extras/greenit.itermcolors", "dark"),
    ("greenit.itermcolors.tmpl", "extras/greenit-light.itermcolors", "light"),
    ("greenit.vim.tmpl", "colors/greenit.vim", None),
    ("greenit-light.vim.tmpl", "colors/greenit-light.vim", "light"),
    # New app integrations (both variants)
    ("bat.tmTheme.tmpl", "bat/greenit-dark.tmTheme", "dark"),
    ("bat.tmTheme.tmpl", "bat/greenit-light.tmTheme", "light"),
    ("fzf.sh.tmpl", "fzf/greenit-dark.sh", "dark"),
    ("fzf.sh.tmpl", "fzf/greenit-light.sh", "light"),
    ("dircolors.tmpl", "dircolors/greenit-dark", "dark"),
    ("dircolors.tmpl", "dircolors/greenit-light", "light"),
    ("starship.toml.tmpl", "starship/greenit-dark.toml", "dark"),
    ("starship.toml.tmpl", "starship/greenit-light.toml", "light"),
    ("tmux.conf.tmpl", "tmux/greenit-dark.conf", "dark"),
    ("tmux.conf.tmpl", "tmux/greenit-light.conf", "light"),
    ("btop.theme.tmpl", "btop/greenit-dark.theme", "dark"),
    ("btop.theme.tmpl", "btop/greenit-light.theme", "light"),
    ("micro.micro.tmpl", "micro/greenit-dark.micro", "dark"),
    ("micro.micro.tmpl", "micro/greenit-light.micro", "light"),
    ("gallery.html.tmpl", "gallery.html", None),
    # Emacs theme (both variants)
    ("emacs-theme.el.tmpl", "emacs/greenit-dark-theme.el", "dark"),
    ("emacs-theme.el.tmpl", "emacs/greenit-light-theme.el", "light"),
    # Non-GUI shell / git / tooling integrations (both variants)
    ("powerlevel10k.zsh.tmpl", "powerlevel10k/greenit-dark.zsh", "dark"),
    ("powerlevel10k.zsh.tmpl", "powerlevel10k/greenit-light.zsh", "light"),
    ("fish-theme.tmpl", "fish/greenit-dark.theme", "dark"),
    ("fish-theme.tmpl", "fish/greenit-light.theme", "light"),
    ("git-config.tmpl", "git/greenit-dark.config", "dark"),
    ("git-config.tmpl", "git/greenit-light.config", "light"),
    ("delta-config.tmpl", "delta/greenit-dark.config", "dark"),
    ("delta-config.tmpl", "delta/greenit-light.config", "light"),
    ("lsd-colors.tmpl", "lsd/greenit-dark.colors.yaml", "dark"),
    ("lsd-colors.tmpl", "lsd/greenit-light.colors.yaml", "light"),
    ("exa-colors.tmpl", "exa/greenit-dark.colors", "dark"),
    ("exa-colors.tmpl", "exa/greenit-light.colors", "light"),
    # v1.3.0 additions: eza — maintained exa successor, identical theme format
    ("eza-colors.tmpl", "eza/greenit-dark.colors", "dark"),
    ("eza-colors.tmpl", "eza/greenit-light.colors", "light"),
    ("ripgrep-config.tmpl", "ripgrep/greenit-dark.rc", "dark"),
    ("ripgrep-config.tmpl", "ripgrep/greenit-light.rc", "light"),
    ("less-termcap.tmpl", "less/greenit-dark.termcap", "dark"),
    ("less-termcap.tmpl", "less/greenit-light.termcap", "light"),
    # Fastfetch config (both variants)
    ("fastfetch-config.tmpl", "fastfetch/greenit-dark.jsonc", "dark"),
    ("fastfetch-config.tmpl", "fastfetch/greenit-light.jsonc", "light"),
    # Additional editors & tools (both variants)
    ("yazi-theme.tmpl", "yazi/greenit-dark.toml", "dark"),
    ("yazi-theme.tmpl", "yazi/greenit-light.toml", "light"),
    ("helix-theme.tmpl", "helix/greenit-dark.toml", "dark"),
    ("helix-theme.tmpl", "helix/greenit-light.toml", "light"),
    ("lazygit-theme.tmpl", "lazygit/greenit-dark.yml", "dark"),
    ("lazygit-theme.tmpl", "lazygit/greenit-light.yml", "light"),
    ("nano-theme.tmpl", "nano/greenit-dark.nanorc", "dark"),
    ("nano-theme.tmpl", "nano/greenit-light.nanorc", "light"),
    ("zellij-theme.tmpl", "zellij/greenit-dark.kdl", "dark"),
    ("zellij-theme.tmpl", "zellij/greenit-light.kdl", "light"),
    # v1.1.0 additions
    ("vivid.conf.tmpl", "vivid/greenit-dark.yml", "dark"),
    ("vivid.conf.tmpl", "vivid/greenit-light.yml", "light"),
    ("foot.ini.tmpl", "foot/greenit-dark.ini", "dark"),
    ("foot.ini.tmpl", "foot/greenit-light.ini", "light"),
    # v1.2.0 additions (all siblings): Xresources + VS Code
    ("xresources.tmpl", "xresources/greenit-dark", "dark"),
    ("xresources.tmpl", "xresources/greenit-light", "light"),
    ("vscode-theme.tmpl", "vscode/greenit-dark-theme.json", "dark"),
    ("vscode-theme.tmpl", "vscode/greenit-light-theme.json", "light"),
]


def main(argv=None):
    args = list(sys.argv[1:] if argv is None else argv)

    if "--version" in args or "-V" in args:
        # The family version lives in palette.json (single source of truth);
        # a hardcoded string here drifted to 1.1.0 while the palette moved on.
        version = json.loads(PALETTE.read_text(encoding="utf-8"))["version"]
        print(f"gen.py {version}")
        return 0

    if "--list" in args:
        for _, output, _ in BUILDS:
            print(output)
        return 0

    only = None
    if "--only" in args:
        index = args.index("--only")
        only = args[index + 1] if index + 1 < len(args) else ""

    with open(PALETTE, encoding="utf-8") as fh:
        palettes = json.load(fh)["variants"]
    validate_palettes(palettes)

    rendered = 0
    for template_name, output, variant in BUILDS:
        if only and only not in output:
            continue
        template = (TEMPLATES / template_name).read_text(encoding="utf-8")
        if variant is None:
            ctx = {"variants": palettes}
        else:
            p = palettes[variant]
            ctx = {
                "P": p,
                "variant": variant,
                "variant_name": "Dark" if variant == "dark" else "Light",
                "is_light": variant == "light",
                "vid": "01" if variant == "dark" else "02",
            }
        text = render(template, ctx)
        out_path = ROOT / output
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(text, encoding="utf-8")
        rendered += 1
        print(f"rendered {out_path}")

    print(f"rendered {rendered} artifacts from {len(palettes)} variants")
    return 0


if __name__ == "__main__":
    sys.exit(main())
