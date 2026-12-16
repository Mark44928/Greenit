# Greenit Palette

Greenit is a green-injected theme family — like energreen but slightly greener.
Every neutral is hue-shifted toward green (grays → sage/moss), and every accent
is a green derivative. Two variants: **Dark** and **Light**.

![Greenit palette preview — Dark and Light variants](assets/palette-preview.svg)

## WCAG Contrast (measured)

Ratios are foreground/background. WCAG 2.0 AA requires ≥ 4.5:1 for normal text.

| Variant | Pair            | Ratio | Pass AA |
|---------|-----------------|-------|---------|
| Dark    | fg / bg         | 12.64 | yes     |
| Dark    | primary / bg    |  9.85 | yes     |
| Dark    | secondary / bg  |  8.54 | yes     |
| Dark    | error / bg      |  5.11 | yes     |
| Dark    | rose / bg       |  5.75 | yes     |
| Dark    | cyan / bg       | 10.15 | yes     |
| Dark    | yellow / bg     |  9.77 | yes     |
| Dark    | comment / bg    |  5.44 | yes     |
| Dark    | color0 / bg     |  1.25 | no*     |
| Dark    | color8 / bg     |  5.44 | yes     |
| Light   | fg / bg         | 11.52 | yes     |
| Light   | primary / bg    |  5.20 | yes     |
| Light   | secondary / bg  |  4.83 | yes     |
| Light   | error / bg      |  5.41 | yes     |
| Light   | rose / bg       |  5.62 | yes     |
| Light   | cyan / bg       |  5.01 | yes     |
| Light   | yellow / bg     |  5.54 | yes     |
| Light   | comment / bg    |  5.41 | yes     |
| Light   | color0 / bg     |  1.09 | no*     |
| Light   | color8 / bg     |  5.41 | yes     |

* Every text-bearing pair (fg, accents, comment, url, ANSI 1-15) passes WCAG AA (>= 4.5:1, enforced by `gen.py:validate_palettes`) in both variants. The only sub-AA slot is ANSI color0, a background slot by design (1.25:1 dark / 1.09:1 light). fg/bg = 12.64:1 (dark), 11.52:1 (light). Light accents were previously reused from the dark variant and failed AA (1.6-3.1:1); they are now darkened per-variant.

## Dark Variant — `#0C1F17`

| Role       | Hex       | Notes             |
|------------|-----------|-------------------|
| bg         | #0C1F17   | deep forest       |
| surface    | #122A1F   | sage lift         |
| fg         | #C9E4CE   | soft sage         |
| comment    | #78997F   | moss              |
| primary    | #7BD88F   | green             |
| secondary  | #63C9A8   | teal-green         |
| yellow     | #B8CC7A   | moss-yellow        |
| rose       | #A88EA0   | forest-rose        |
| cyan       | #7FD7C4   | olive-cyan         |
| error      | #C07A6E   | muted error        |

## Light Variant — `#F2F7EF`

| Role       | Hex       | Notes             |
|------------|-----------|-------------------|
| bg         | #F2F7EF   | pale sage         |
| surface    | #E6EFE2   | green mist        |
| fg         | #24382C   | deep pine         |
| comment    | #56695C   | sage-gray          |
| primary    | #237635   | green             |
| secondary  | #2A7960   | teal-green         |
| yellow     | #5A6928   | moss-yellow        |
| rose       | #755A6D   | forest-rose        |
| cyan       | #257665   | olive-cyan         |
| error      | #9A4F43   | muted error        |

## ANSI 16-Color Table

### Dark

| Var        | Hex       | Notes              |
|------------|-----------|--------------------|
| background | #0C1F17   | deep forest        |
| foreground | #C9E4CE   | soft sage          |
| cursor     | #C9E4CE   | soft sage          |
| color0     | #1A331C   | black (dark green) |
| color1     | #A88EA0   | red (rose)         |
| color2     | #7BD88F   | green (primary)    |
| color3     | #B8CC7A   | yellow (moss)      |
| color4     | #63C9A8   | blue (teal-green)  |
| color5     | #A88EA0   | magenta (rose)     |
| color6     | #7FD7C4   | cyan (olive-cyan)  |
| color7     | #A7C4A3   | white (soft sage)  |
| color8     | #78997F   | bright black (sage)|
| color9     | #D4B4C0   | bright red (rose)  |
| color10    | #9BEDAF   | bright green       |
| color11    | #D4E49A   | bright yellow      |
| color12    | #8FE4C4   | bright blue        |
| color13    | #D4B4C0   | bright magenta     |
| color14    | #A7EBDC   | bright cyan        |
| color15    | #C9E4CE   | bright white (sage)|

### Light

| Var        | Hex       | Notes              |
|------------|-----------|--------------------|
| background | #F2F7EF   | pale sage          |
| foreground | #24382C   | deep pine          |
| cursor     | #24382C   | deep pine          |
| color0     | #E6EFE2   | black (green mist) |
| color1     | #9A4F43   | red (muted error)  |
| color2     | #237635   | green (primary)    |
| color3     | #65762D   | yellow (moss)      |
| color4     | #2A7960   | blue (teal-green)  |
| color5     | #755A6D   | magenta (rose)     |
| color6     | #257665   | cyan (olive-cyan)  |
| color7     | #56695C   | white (soft sage)  |
| color8     | #56695C   | bright black (sage-gray)|
| color9     | #8A473C   | bright red (muted error)|
| color10    | #206A30   | bright green       |
| color11    | #5A6928   | bright yellow      |
| color12    | #266C56   | bright blue        |
| color13    | #695162   | bright magenta     |
| color14    | #21695A   | bright cyan        |
| color15    | #24382C   | bright white       |

## Additional generated targets

| Target | Artifacts | Notes |
|---|---|---|
| Xresources | `xresources/greenit-dark`, `xresources/greenit-light` | st/xterm/urxvt (`*.color0`-`*.color15`); also an `install.sh` target |
| VS Code | `vscode/greenit-dark-theme.json`, `vscode/greenit-light-theme.json` | workbench `colors` + `tokenColors`; paste into a theme extension or `workbench.colorCustomizations` |
| Ghostty | `extras/ghostty[-light]` | now also carries `selection-background`/`selection-foreground` |
| eza | `eza/greenit-dark.colors`, `eza/greenit-light.colors` | new in 1.3.0 — maintained exa successor, identical theme format; set `EXA_COLORS` (portable across exa/eza; eza 0.23.5 also reads `EZA_COLORS`, which wins when both are set), stripping comments and joining pairs with colons |

`gen.py` validates `palette.json` on every run: `#RRGGBB` format, 16 ANSI
entries, and WCAG AA (>= 4.5:1) for every text-bearing pair (ANSI color0
exempt). A failing palette aborts `make gen` instead of shipping unreadable
artifacts.
