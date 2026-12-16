# AGENTS.md — Greenit

## What this repo is

A **generated theme family**: every color artifact is rendered from a single `palette.json` by `gen.py` (stdlib only, no dependencies). Two variants — dark (`greenit`) and light (`greenit-light`).

**Only these are editable sources of truth:**

| Path | Role |
|---|---|
| `palette.json` | All colors, both variants (also carries `version`) |
| `gen.py` | Renderer + `BUILDS` list (70 artifacts, 37 templates) |
| `templates/*.tmpl` | One template per app format |
| `tests/contrast.py` | Regenerates the WCAG table inside `palette.md` |
| `test-colorscheme.sh` | Vim colorscheme load test |
| `tests/install-smoke.sh` | Installer smoke test (fake HOME; install → uninstall round-trip; CI runs it) |
| `Makefile` | Dev targets |
| `install.sh` | One-command theme installer (detect, backup, copy; never edits app configs) |
| `lua/greenit/init.lua` | Neovim plugin wrapper for `lazy.nvim`/`vim.pack` |
| `docs/` | Neovim screenshots and the `demo.lua` capture fixture |
| `README.md`, `palette.md`, `assets/` | Hand-maintained docs (partially generated — see below) |

Everything else — `colors/`, `termux/`, `extras/`, `bat/`, `btop/`, `delta/`, `dircolors/`, `emacs/`, `exa/`, `eza/`, `fastfetch/`, `fish/`, `foot/`, `fzf/`, `git/`, `helix/`, `lazygit/`, `less/`, `lsd/`, `micro/`, `nano/`, `powerlevel10k/`, `ripgrep/`, `starship/`, `tmux/`, `vivid/`, `yazi/`, `zellij/`, `xresources/`, `vscode/` — is **generated**. Hand-editing is overwritten by `make gen` and breaks the drift gate.

## Palette validation (v1.2.0)

`gen.py:validate_palettes` runs on every generation: all colors must be `#RRGGBB`, `ansi` must have 16 entries, and every text-bearing pair (fg, url, comment, accents, ANSI 1-15, selection pair) must meet WCAG AA >= 4.5:1 vs the variant background (ANSI color0 exempt — background slot). Accent-as-background pairs must clear 3:1. A failing palette aborts `make gen` with a named pair/ratio.

## Commands

```bash
make gen        # python3 ./gen.py — render all 70 artifacts
make contrast   # python3 tests/contrast.py — rewrite the WCAG table in palette.md (idempotent)
make test       # bash ./test-colorscheme.sh (Vim load test, skips if no vim)
                # + node tests/test_gallery_copy.mjs (gallery copy-path logic)
make check      # gen + contrast + git diff --exit-code + test   ← the gate;
                # CI runs these plus tests/install-smoke.sh
```

**Order matters.** `check` runs `gen` then `contrast` then the drift check. Never run `git diff` after `gen` but before `contrast` — the regenerated `palette.md` table will show up as false drift.

Invoke scripts through the interpreter or Makefile — `gen.py`, `test-colorscheme.sh` carry the Termux shebang `#!/data/data/com.termux/files/usr/bin/env bash|python3`, so `./gen.py` is not portable (that is why the Makefile writes `python3 ./gen.py`).

## The drift contract

`gen.py` must leave `git diff` empty — output is byte-identical to the committed files. That is the whole verification model: there are no unit tests for the artifacts.

- `git diff --exit-code` does **not** see untracked files. A new `BUILDS` entry whose artifact was never `git add`ed passes `make check` silently — also check `git status --porcelain`.
- Generated files end with a trailing newline; stray whitespace is drift.

## Change workflows

**Change a color** → edit `palette.json` → `make gen` → `make contrast` → review `git diff` → `make test` → **then hand-update `README.md` + `palette.md`** (palette table, ANSI 16-color table are not generated).

**Add an app integration** → write `templates/<app>.tmpl` → add one `BUILDS` row per variant in `gen.py` → `make gen` → add install instructions under README "Quick Install".

## `BUILDS` convention (see `BUILDS` in `gen.py`)

Rows are `(template, output path, variant | None)`. Use `None` only when one file renders **both** variants (currently just `wezterm.lua`, `greenit.vim`); everything else is one file per variant, `dark` + `light`.

## Template language (gen.py, no Jinja)

- Interpolation: `${variant}`, `${P.<section>.<key>}`, arrays `${P.ansi[0]}`, dotted paths `${P.editor.surface}`.
- Transform functions: `${rgb:P.fg}` (r,g,b) · `${rgb3:P.fg}` (#rgb) · `${ansi256:P.fg}` (nearest 256-color index) · `${rgb_r|rgb_g|rgb_b:P.fg}` (3-decimal 0–1) · `${nohash:P.fg}` (bare hex for INI-style configs).
- Conditionals: `{{#variant dark}} … {{/variant}}` and `{{#if variant == "dark"}} … {{#else}} … {{/if}}`, plus `{{#if is_light}}`; `not ` prefix works.
- `P`, `variant`, `is_light` are only defined **inside** a `{{#variant}}` block (or per-variant rows).
- Errors fail loud, never silent: unknown key → `KeyError`, unknown function/condition → `KeyError`, unclosed section → `RuntimeError`. A typo in a template breaks `make gen`; that is intended.

## Vim colorscheme specifics

- `colors/greenit.vim` holds both variants; `colors/greenit-light.vim` is a 3-line shim (`let g:greenit_light = 1` → `runtime! colors/greenit.vim`). Edit the template, never the outputs.
- The test asserts `hi Normal` shows `guifg=#C9E4CE guibg=#0C1F17` (dark) / `#24382C` on `#F2F7EF` (light) and that `g:colors_name` is right.
- It runs Vim headless in ex mode with `:redir` into a mktemp file and asserts on the **captured output, never Vim's exit code** — a colorscheme error makes Vim exit non-zero but that must not trip `set -e`.
- Without vim installed the test prints "vim not installed — skipping" and exits **0**, so a local green `make test` proves nothing; CI has vim.

## Gotchas

- Scripts resolve `TMPDIR` themselves (caller → Termux default → `mktemp -d`). Don't hardcode a path; the Termux default doesn't exist on CI runners.
- `README.md` hardcodes the WCAG fg/bg ratios (12.64 dark / 11.52 light) — `make contrast` only rewrites the table in `palette.md`, so verify that README line by hand after a palette change.
- `CONTRIBUTING.md`'s Vim commands are the interactive form; `test-colorscheme.sh` is the authoritative headless check.

## Conventions

- Branch `master` (tracks `origin/master`). Commit only when explicitly asked. Style: short imperative; `feat:` / `fix:` / `docs:` prefixes in use.
- MIT. No linters — `make check` is the whole gate.
