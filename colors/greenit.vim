" Greenit color scheme: a green-injected theme family (dark + light).
" Recipe: energreen, slightly greener — every neutral hue-shifted toward
" green, every accent a green derivative.
"
" Two names, one file:
"   :colorscheme greenit       -> dark variant
"   :colorscheme greenit-light -> light variant (shim sets flag, sources this)
"
" termguicolors-first with cterm=256 fallbacks for every group.

if exists('syntax_on') && !exists('g:colors_name')
  syntax enable
endif
let s:light = !empty($GREENIT_LIGHT) && $GREENIT_LIGHT ==# '1'
let s:light = s:light || (exists('g:greenit_light') && g:greenit_light)
let s:name = s:light ? 'greenit-light' : 'greenit'
" Clear the variant flags now that they are read: otherwise loading
" :colorscheme greenit (dark) after greenit-light in the same session
" would keep the light variant active.
let $GREENIT_LIGHT = ''
if exists('g:greenit_light')
  unlet g:greenit_light
endif
" set background BEFORE clearing/defining highlights: changing bg resets
" colorscheme state, so it must come first.
execute "set background=" . (s:light ? 'light' : 'dark')
hi clear
if exists('syntax_reset')
  let b:current_after_color = 0
endif
" set g:colors_name AFTER set background (Vim resets colorscheme state on bg change)
let g:colors_name = s:name
if has('termguicolors') || has('gui_running')
  let s:term = 1
else
  let s:term = 0
endif

" ---- palette (per variant, rendered from palette.json) ----
" dark:  bg #0C1F17 surface #122A1F fg #C9E4CE comment #78997F
"        accents: primary #7BD88F secondary #63C9A8 yellow #B8CC7A
"                 rose #A88EA0 cyan #7FD7C4 error #C07A6E
" light: bg #F2F7EF surface #E6EFE2 fg #24382C comment #56695C
"        accents: primary #237635 secondary #2A7960 yellow #5A6928
"                 rose #755A6D cyan #257665 error #9A4F43
" The cterm=256 fallbacks below are each variant's nearest 256-color
" palette matches (same mapping exa/less use), never a shared set.


if s:light
  let s:bg   = '#F2F7EF'
  let s:surf = '#E6EFE2'
  let s:fg   = '#24382C'
  let s:cm   = '#56695C'
  let s:p    = '#237635'
  let s:s    = '#2A7960'
  let s:y    = '#5A6928'
  let s:r    = '#755A6D'
  let s:c    = '#257665'
  let s:e    = '#9A4F43'
  let s:bg_hi   = '#E6EFE2'
  let s:bor     = '#A8BFAF'
  let s:sha     = 'rgba(0,0,0,.25)'
  let s:ct_bg   = 255
  let s:ct_fg   = 236
  let s:ct_surf = 254
  let s:ct_cm   = 59
  let s:ct_p    = 29
  let s:ct_s    = 29
  let s:ct_y    = 58
  let s:ct_r    = 242
  let s:ct_c    = 29
  let s:ct_e    = 95
else
  let s:bg   = '#0C1F17'
  let s:surf = '#122A1F'
  let s:fg   = '#C9E4CE'
  let s:cm   = '#78997F'
  let s:p    = '#7BD88F'
  let s:s    = '#63C9A8'
  let s:y    = '#B8CC7A'
  let s:r    = '#A88EA0'
  let s:c    = '#7FD7C4'
  let s:e    = '#C07A6E'
  let s:bg_hi   = '#122A1F'
  let s:bor     = '#78997F'
  let s:sha     = 'rgba(0,0,0,.45)'
  let s:ct_bg   = 233
  let s:ct_fg   = 188
  let s:ct_surf = 234
  let s:ct_cm   = 102
  let s:ct_p    = 114
  let s:ct_s    = 79
  let s:ct_y    = 150
  let s:ct_r    = 139
  let s:ct_c    = 116
  let s:ct_e    = 137
endif

" ---- helper: define a group in both guicolors and cterm ----
func! s:H(name, guifg, guibg, ctermfg, ctermbg, attr)
  let l:cmd = 'hi ' . a:name
  if s:term
    if a:guifg != 'none'
      let l:cmd .= ' guifg=' . a:guifg
    endif
    if a:guibg != 'none'
      let l:cmd .= ' guibg=' . a:guibg
    endif
  endif
  if a:ctermfg != 'none'
    let l:cmd .= ' ctermfg=' . a:ctermfg
  endif
  if a:ctermbg != 'none'
    let l:cmd .= ' ctermbg=' . a:ctermbg
  endif
  let l:cmd .= ' gui=' . a:attr . ' cterm=' . a:attr
  exe l:cmd
endfunc

" ---- editor UI ----
call s:H('Normal', s:fg, s:bg, s:ct_fg, s:ct_bg, 'none')
call s:H('NormalNC', s:fg, s:bg, s:ct_fg, s:ct_bg, 'none')
call s:H('CursorLine', 'none', s:bg_hi, 'none', s:ct_surf, 'none')
call s:H('LineNr', s:cm, s:bg, s:ct_cm, s:ct_bg, 'none')
call s:H('CursorLineNr', s:p, s:bg, s:ct_p, s:ct_bg, 'bold')
call s:H('SignColumn', s:cm, s:bg, s:ct_cm, s:ct_bg, 'none')
call s:H('VertSplit', s:cm, s:cm, s:ct_cm, s:ct_cm, 'none')
call s:H('WinSeparator', s:cm, 'none', s:ct_cm, 'none', 'none')
call s:H('StatusLine', s:fg, s:bg_hi, s:ct_fg, s:ct_surf, 'none')
call s:H('StatusLineNC', s:cm, s:bg, s:ct_cm, s:ct_bg, 'none')
call s:H('TabLine', s:fg, s:surf, s:ct_fg, s:ct_surf, 'none')
call s:H('TabLineSel', s:bg, s:p, s:ct_bg, s:ct_p, 'bold')
call s:H('TabLineFill', s:cm, s:bg, s:ct_cm, s:ct_bg, 'none')
call s:H('Pmenu', s:fg, s:bg_hi, s:ct_fg, s:ct_surf, 'none')
call s:H('PmenuSel', s:bg, s:p, s:ct_bg, s:ct_p, 'bold')
call s:H('PmenuSbar', s:fg, s:surf, s:ct_fg, s:ct_surf, 'none')
call s:H('PmenuThumb', s:cm, s:cm, s:ct_cm, s:ct_cm, 'none')
call s:H('Visual', s:bg, s:p, s:ct_bg, s:ct_p, 'none')
call s:H('VisualNOS', s:bg, s:p, s:ct_bg, s:ct_p, 'none')
call s:H('Search', s:bg, s:y, s:ct_bg, s:ct_y, 'none')
call s:H('IncSearch', s:bg, s:c, s:ct_bg, s:ct_c, 'none')
call s:H('MatchParen', s:bg, s:y, s:ct_bg, s:ct_y, 'bold')
call s:H('Folded', s:cm, s:bg_hi, s:ct_cm, s:ct_surf, 'none')
call s:H('FoldColumn', s:cm, s:bg, s:ct_cm, s:ct_bg, 'none')
call s:H('ErrorMsg', s:bg, s:e, s:ct_bg, s:ct_e, 'bold')
call s:H('Todo', s:bg, s:y, s:ct_bg, s:ct_y, 'bold')
call s:H('SpecialKey', s:cm, s:bg, s:ct_cm, s:ct_bg, 'none')
call s:H('Title', s:p, 'none', s:ct_p, 'none', 'bold')
call s:H('Tag', s:p, 'none', s:ct_p, 'none', 'none')
call s:H('Moved', s:y, 'none', s:ct_y, 'none', 'none')
call s:H('ModeMsg', s:p, 'none', s:ct_p, 'none', 'bold')
call s:H('MsgArea', s:fg, s:bg, s:ct_fg, s:ct_bg, 'none')
call s:H('Question', s:e, 'none', s:ct_e, 'none', 'none')
call s:H('MoreMsg', s:p, 'none', s:ct_p, 'none', 'none')
call s:H('WarningMsg', s:e, 'none', s:ct_e, 'none', 'none')

" ---- diff ----
call s:H('DiffAdd', s:bg, s:p, s:ct_bg, s:ct_p, 'none')
call s:H('DiffChange', s:bg, s:c, s:ct_bg, s:ct_c, 'none')
call s:H('DiffDelete', s:bg, s:e, s:ct_bg, s:ct_e, 'none')
call s:H('DiffText', s:bg, s:y, s:ct_bg, s:ct_y, 'none')

" ---- health (Neovim :checkhealth) ----
call s:H('healthSuccess', s:p, 'none', s:ct_p, 'none', 'none')
call s:H('healthError', s:e, 'none', s:ct_e, 'none', 'none')
call s:H('healthWarning', s:y, 'none', s:ct_y, 'none', 'none')
call s:H('healthInfo', s:c, 'none', s:ct_c, 'none', 'none')

" ---- Neovim floats ----
call s:H('NormalFloat', s:fg, s:surf, s:ct_fg, s:ct_surf, 'none')
call s:H('FloatBorder', s:cm, s:surf, s:ct_cm, s:ct_surf, 'none')
hi! link NormalFloatShadow NormalFloat

" ---- syntax ----
call s:H('Comment', s:cm, 'none', s:ct_cm, 'none', 'italic')
call s:H('Constant', s:r, 'none', s:ct_r, 'none', 'none')
call s:H('String', s:p, 'none', s:ct_p, 'none', 'none')
call s:H('Character', s:r, 'none', s:ct_r, 'none', 'none')
call s:H('Number', s:c, 'none', s:ct_c, 'none', 'none')
call s:H('Boolean', s:c, 'none', s:ct_c, 'none', 'bold')
call s:H('Float', s:c, 'none', s:ct_c, 'none', 'none')
call s:H('Identifier', s:fg, 'none', s:ct_fg, 'none', 'none')
call s:H('Function', s:s, 'none', s:ct_s, 'none', 'bold')
call s:H('Keyword', s:p, 'none', s:ct_p, 'none', 'bold')
call s:H('Statement', s:p, 'none', s:ct_p, 'none', 'bold')
call s:H('Conditional', s:p, 'none', s:ct_p, 'none', 'bold')
call s:H('Repeat', s:p, 'none', s:ct_p, 'none', 'bold')
call s:H('Label', s:r, 'none', s:ct_r, 'none', 'none')
call s:H('Operator', s:y, 'none', s:ct_y, 'none', 'none')
call s:H('Type', s:c, 'none', s:ct_c, 'none', 'none')
call s:H('Typedef', s:c, 'none', s:ct_c, 'none', 'bold')
call s:H('Structure', s:c, 'none', s:ct_c, 'none', 'none')
call s:H('StorageClass', s:c, 'none', s:ct_c, 'none', 'bold')
call s:H('PreProc', s:r, 'none', s:ct_r, 'none', 'none')
call s:H('PreCondit', s:r, 'none', s:ct_r, 'none', 'none')
call s:H('Include', s:r, 'none', s:ct_r, 'none', 'none')
call s:H('Define', s:r, 'none', s:ct_r, 'none', 'none')
call s:H('Macro', s:r, 'none', s:ct_r, 'none', 'none')
call s:H('Special', s:y, 'none', s:ct_y, 'none', 'none')
call s:H('SpecialChar', s:e, 'none', s:ct_e, 'none', 'none')
call s:H('SpecialComment', s:cm, 'none', s:ct_cm, 'none', 'italic')
call s:H('Debug', s:e, 'none', s:ct_e, 'none', 'none')
call s:H('DebugToPassed', s:p, 'none', s:ct_p, 'none', 'none')
call s:H('DebugFail', s:e, 'none', s:ct_e, 'none', 'none')
call s:H('Error', s:bg, s:e, s:ct_bg, s:ct_e, 'bold')

" ---- Tree-sitter captures ----
" silent! suppresses W18 in Vim 9 (Neovim supports '@' dotted names)
silent! call s:H('@variable', s:fg, 'none', s:ct_fg, 'none', 'none')
silent! call s:H('@variable.builtin', s:r, 'none', s:ct_r, 'none', 'none')
silent! call s:H('@variable.parameter', s:r, 'none', s:ct_r, 'none', 'none')
silent! call s:H('@variable.functional', s:s, 'none', s:ct_s, 'none', 'none')
silent! call s:H('@comment', s:cm, 'none', s:ct_cm, 'none', 'italic')
silent! call s:H('@comment.error', s:e, 'none', s:ct_e, 'none', 'italic')
silent! call s:H('@comment.warning', s:y, 'none', s:ct_y, 'none', 'italic')
silent! call s:H('@comment.note', s:c, 'none', s:ct_c, 'none', 'italic')
silent! call s:H('@comment.todo', s:bg, s:y, s:ct_bg, s:ct_y, 'bold')
silent! call s:H('@string', s:p, 'none', s:ct_p, 'none', 'none')
silent! call s:H('@string.regexp', s:e, 'none', s:ct_e, 'none', 'none')
silent! call s:H('@string.escape', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@string.special', s:y, 'none', s:ct_y, 'none', 'none')
silent! call s:H('@string.special.symbol', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@character', s:r, 'none', s:ct_r, 'none', 'none')
silent! call s:H('@number', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@boolean', s:c, 'none', s:ct_c, 'none', 'bold')
silent! call s:H('@float', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@function', s:s, 'none', s:ct_s, 'none', 'bold')
silent! call s:H('@function.builtin', s:y, 'none', s:ct_y, 'none', 'bold')
silent! call s:H('@function.macro', s:p, 'none', s:ct_p, 'none', 'bold')
silent! call s:H('@function.conditional', s:p, 'none', s:ct_p, 'none', 'bold')
silent! call s:H('@keyword', s:p, 'none', s:ct_p, 'none', 'bold')
silent! call s:H('@keyword.directive', s:r, 'none', s:ct_r, 'none', 'none')
silent! call s:H('@keyword.import', s:r, 'none', s:ct_r, 'none', 'none')
silent! call s:H('@keyword.modifier', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@keyword.repeat', s:p, 'none', s:ct_p, 'none', 'bold')
silent! call s:H('@keyword.conditional', s:p, 'none', s:ct_p, 'none', 'bold')
silent! call s:H('@type', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@type.builtin', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@type.primitive', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@constant', s:r, 'none', s:ct_r, 'none', 'none')
silent! call s:H('@constant.builtin', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@constant.macro', s:y, 'none', s:ct_y, 'none', 'none')
silent! call s:H('@namespace', s:fg, 'none', s:ct_fg, 'none', 'none')
silent! call s:H('@module', s:fg, 'none', s:ct_fg, 'none', 'none')
silent! call s:H('@property', s:r, 'none', s:ct_r, 'none', 'none')
silent! call s:H('@parameter', s:r, 'none', s:ct_r, 'none', 'none')
silent! call s:H('@text', s:fg, 'none', s:ct_fg, 'none', 'none')
silent! call s:H('@text.strong', s:fg, 'none', s:ct_fg, 'none', 'bold')
silent! call s:H('@text.emphasis', s:fg, 'none', s:ct_fg, 'none', 'italic')
silent! call s:H('@text.literal', s:p, 'none', s:ct_p, 'none', 'none')
silent! call s:H('@text.uri', s:c, 'none', s:ct_c, 'none', 'underline')
silent! call s:H('@text.todo', s:bg, s:y, s:ct_bg, s:ct_y, 'bold')
silent! call s:H('@text.note', s:c, 'none', s:ct_c, 'none', 'none')
silent! call s:H('@text.warning', s:y, 'none', s:ct_y, 'none', 'none')
silent! call s:H('@text.error', s:e, 'none', s:ct_e, 'none', 'none')
silent! call s:H('@text.diff.add', s:bg, s:p, s:ct_bg, s:ct_p, 'none')
silent! call s:H('@text.diff.delete', s:bg, s:e, s:ct_bg, s:ct_e, 'none')
silent! call s:H('@text.diff.change', s:bg, s:c, s:ct_bg, s:ct_c, 'none')
silent! call s:H('@text.diff.end', s:bg, s:y, s:ct_bg, s:ct_y, 'none')

" ---- links (silent! suppresses W18 in Vim 9; no-op in Neovim) ----
silent! hi! link @text.literal String
silent! hi! link @text.quote String
silent! hi! link @text.uri String
silent! hi! link @text.strong Bold
silent! hi! link @constant.builtin Boolean
" ---- end ----
unlet s:term
let g:greenit_loaded = 1
