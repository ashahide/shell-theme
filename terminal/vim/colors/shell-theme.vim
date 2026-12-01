" shell-theme: dark, muted-teal colorscheme for Vim and Neovim.
" Palette from tokens.json (github.com/ashahide/shell-theme). Needs termguicolors.
"   :colorscheme shell-theme

highlight clear
if exists('syntax_on') | syntax reset | endif
set background=dark
if has('termguicolors') | set termguicolors | endif
let g:colors_name = 'shell-theme'

" Palette
let s:bg      = '#0b0b0b'  " bg
let s:raised  = '#111415'  " bg-raised
let s:rule    = '#1f2a2c'  " rule
let s:scroll  = '#2b3a3c'  " scrollbar
let s:accent  = '#5fb8ac'  " accent (teal)
let s:dim     = '#3d7f76'  " accent-dim
let s:text    = '#e6e8ea'  " text
let s:muted   = '#8a9499'  " muted
let s:red     = '#e08f8f'  " ansi red / error
let s:green   = '#8cc7a1'  " ansi green
let s:yellow  = '#d8c38a'  " ansi yellow
let s:blue    = '#7fa6d6'  " ansi blue
let s:magenta = '#b99ad6'  " ansi magenta
let s:cyan2   = '#82d1c6'  " ansi bright-cyan

function! s:hi(group, fg, bg, attr) abort
  execute 'highlight' a:group
        \ 'guifg=' . (a:fg ==# '' ? 'NONE' : a:fg)
        \ 'guibg=' . (a:bg ==# '' ? 'NONE' : a:bg)
        \ 'gui=' . (a:attr ==# '' ? 'NONE' : a:attr)
        \ 'cterm=' . (a:attr ==# '' ? 'NONE' : a:attr)
endfunction

" Editor
call s:hi('Normal',       s:text,   s:bg,     '')
call s:hi('NormalFloat',  s:text,   s:raised, '')
call s:hi('FloatBorder',  s:rule,   s:raised, '')
call s:hi('Cursor',       s:bg,     s:accent, '')
call s:hi('CursorLine',   '',       s:raised, '')
call s:hi('CursorColumn', '',       s:raised, '')
call s:hi('ColorColumn',  '',       s:raised, '')
call s:hi('LineNr',       s:scroll, '',       '')
call s:hi('CursorLineNr', s:accent, s:raised, 'bold')
call s:hi('SignColumn',   s:muted,  s:bg,     '')
call s:hi('FoldColumn',   s:muted,  s:bg,     '')
call s:hi('Folded',       s:muted,  s:raised, 'italic')
call s:hi('VertSplit',    s:rule,   s:bg,     '')
call s:hi('WinSeparator', s:rule,   s:bg,     '')
call s:hi('StatusLine',   s:text,   s:raised, '')
call s:hi('StatusLineNC', s:muted,  s:raised, '')
call s:hi('TabLine',      s:muted,  s:raised, '')
call s:hi('TabLineSel',   s:accent, s:bg,     'bold')
call s:hi('TabLineFill',  '',       s:raised, '')
call s:hi('Visual',       s:bg,     s:accent, '')
call s:hi('Search',       s:bg,     s:yellow, '')
call s:hi('IncSearch',    s:bg,     s:accent, 'bold')
call s:hi('CurSearch',    s:bg,     s:accent, 'bold')
call s:hi('MatchParen',   s:accent, s:rule,   'bold')
call s:hi('Pmenu',        s:text,   s:raised, '')
call s:hi('PmenuSel',     s:bg,     s:accent, 'bold')
call s:hi('PmenuSbar',    '',       s:rule,   '')
call s:hi('PmenuThumb',   '',       s:scroll, '')
call s:hi('NonText',      s:rule,   '',       '')
call s:hi('Whitespace',   s:rule,   '',       '')
call s:hi('SpecialKey',   s:scroll, '',       '')
call s:hi('EndOfBuffer',  s:rule,   '',       '')
call s:hi('Directory',    s:accent, '',       'bold')
call s:hi('Title',        s:accent, '',       'bold')
call s:hi('ModeMsg',      s:accent, '',       'bold')
call s:hi('MoreMsg',      s:accent, '',       '')
call s:hi('Question',     s:accent, '',       '')
call s:hi('WarningMsg',   s:yellow, '',       '')
call s:hi('ErrorMsg',     s:red,    '',       'bold')
call s:hi('WildMenu',     s:bg,     s:accent, '')
call s:hi('QuickFixLine', '',       s:raised, 'bold')

" Syntax: teal for keywords, soft hues for literals, muted comments
call s:hi('Comment',      s:muted,   '', 'italic')
call s:hi('Constant',     s:yellow,  '', '')
call s:hi('String',       s:green,   '', '')
call s:hi('Character',    s:green,   '', '')
call s:hi('Number',       s:yellow,  '', '')
call s:hi('Boolean',      s:yellow,  '', '')
call s:hi('Float',        s:yellow,  '', '')
call s:hi('Identifier',   s:text,    '', '')
call s:hi('Function',     s:blue,    '', '')
call s:hi('Statement',    s:accent,  '', 'bold')
call s:hi('Keyword',      s:accent,  '', 'bold')
call s:hi('Conditional',  s:accent,  '', 'bold')
call s:hi('Repeat',       s:accent,  '', 'bold')
call s:hi('Exception',    s:accent,  '', 'bold')
call s:hi('Operator',     s:cyan2,   '', '')
call s:hi('PreProc',      s:magenta, '', '')
call s:hi('Include',      s:magenta, '', '')
call s:hi('Type',         s:magenta, '', '')
call s:hi('StorageClass', s:accent,  '', '')
call s:hi('Structure',    s:magenta, '', '')
call s:hi('Special',      s:cyan2,   '', '')
call s:hi('Delimiter',    s:muted,   '', '')
call s:hi('Underlined',   s:accent,  '', 'underline')
call s:hi('Todo',         s:bg,      s:yellow, 'bold')
call s:hi('Error',        s:red,     '', 'bold')

" Diffs, spelling, diagnostics
call s:hi('DiffAdd',      s:green,   '#13201a', '')
call s:hi('DiffChange',   s:yellow,  '#1f1c12', '')
call s:hi('DiffDelete',   s:red,     '#221314', '')
call s:hi('DiffText',     s:bg,      s:yellow,  'bold')
call s:hi('SpellBad',     s:red,     '', 'undercurl')
call s:hi('SpellCap',     s:yellow,  '', 'undercurl')
call s:hi('DiagnosticError', s:red,    '', '')
call s:hi('DiagnosticWarn',  s:yellow, '', '')
call s:hi('DiagnosticInfo',  s:blue,   '', '')
call s:hi('DiagnosticHint',  s:muted,  '', '')
call s:hi('DiagnosticUnderlineError', '', '', 'undercurl')
call s:hi('DiagnosticUnderlineWarn',  '', '', 'undercurl')

" Neovim :terminal uses the same 16 colors as the terminal emulator theme
if has('nvim')
  let g:terminal_color_0  = '#1f2a2c' | let g:terminal_color_8  = '#8a9499'
  let g:terminal_color_1  = '#e08f8f' | let g:terminal_color_9  = '#f0aaaa'
  let g:terminal_color_2  = '#8cc7a1' | let g:terminal_color_10 = '#a8dcb9'
  let g:terminal_color_3  = '#d8c38a' | let g:terminal_color_11 = '#eed9a3'
  let g:terminal_color_4  = '#7fa6d6' | let g:terminal_color_12 = '#9fc0ea'
  let g:terminal_color_5  = '#b99ad6' | let g:terminal_color_13 = '#d0b5ea'
  let g:terminal_color_6  = '#5fb8ac' | let g:terminal_color_14 = '#82d1c6'
  let g:terminal_color_7  = '#c9cfd2' | let g:terminal_color_15 = '#f4f6f7'
endif
