runtime! archlinux.vim

" System clipboard (requires +clipboard)
set clipboard^=unnamed,unnamedplus

" Additional settings
set undodir=$XDG_DATA_HOME/vim/undo
set directory=$XDG_DATA_HOME/vim/swap
set backupdir=$XDG_DATA_HOME/vim/backup
set viewdir=$XDG_DATA_HOME/vim/view
set viminfo+='1000,n$XDG_DATA_HOME/vim/viminfo
set runtimepath=$XDG_CONFIG_HOME/vim,$VIMRUNTIME,$XDG_CONFIG_HOME/vim/after,$XDG_CONFIG_HOME/vim/colors
set showmatch                               " when a bracket is inserted, briefly jump to the matching line
set incsearch smartcase ignorecase hlsearch " incremental search, find as you type word
set cursorline                              " highlight the cursor line
set scrolloff=10
set complete+=kspell                        " autocompletion with spellcheck
set foldmethod=manual
set foldlevel=99
set ruler                                   " display the cursor position on the last column of the line
set modeline                                " enable vim modelines
set number                                  " enable line numbers
set relativenumber                          " relative line numbers
set confirm                                 " ask confirmation like save before quit.
set wildmenu                                " Tab completion menu when using command mode
set expandtab                               " Tab key inserts spaces not tabs
set softtabstop=4                           " spaces to enter for each tab
set shiftwidth=4                            " amount of spaces for indentation
set shortmess+=aAcIws                       " Hide or shorten certain messages
set splitbelow splitright                   " split on the right instead of below
set rtp+=/usr/lib/python3.14/site-packages/powerline/bindings/vim
set wildmode=longest,list,full              " Enable autocompletion ctrl+n to activate

let g:netrw_banner = 0
let g:netrw_altv = 1
let g:netrw_liststyle = 3
let g:netrw_browse_split = 4

" NERDTree config
let g:NERDTreeChDirMode     = 2
let g:NERDTreeIgnore        = ['\~$', '\.swp$', '\.o$', '\.hi$']
let g:NERDTreeSortOrder     = ['^__\.py$', '\/$', '*', '\~$']
let g:NERDTreeShowBookmarks = 1
let g:NERDTreeShowHidden    = 1
let g:NERDTreeMinimalUI     = 1
let g:NERDTreeWinSize       = 40
" <F9> - Toggle NERDTree file explorer
nnoremap <silent> <F9> :NERDTreeToggle<CR>

let g:powerline_pycmd="py3"
let g:indentLine_enable = 0
let g:indentLine_color_term = 21
let g:indentLine_color_tty_light = 7
let g:indentLine_color_dark = 1
let g:indentLine_char_list = ['|', '¦', '┆', '┊']

" Snippets
let g:UltiSnipsExpandTrigger="<tab>" " Trigger to expand snippets
let g:UltiSnipsJumpForwardTrigger="<c-j>" " Jump to next placeholder
let g:UltiSnipsJumpBackwardTrigger="<c-k>" " Jump to previous placeholder
" let g:UltiSnipsSnippetDirectories="UltiSnips"

" ------ leader mapping ------
let g:mapleader = "\<Space>"

" ------ enable additional features ------

" enable mouse
set mouse=a
if has('mouse_sgr')
    set ttymouse=sgr
endif

syntax on
set linebreak breakindent

" COLORSCHEMES
try
    colorscheme vim-like
catch
    colorscheme slate
endtry

augroup CustomCursorLine
    au!
    au VimEnter * :hi CursorLine cterm=underline
augroup END

set laststatus=2
let g:rehash256 = 1
set noshowmode

" Plugins
call plug#begin()
Plug 'vim-airline/vim-airline'
Plug 'vim-airline/vim-airline-themes'
Plug 'prabirshrestha/vim-lsp'
Plug 'mattn/vim-lsp-settings'
" Asyncomplete and its sources
Plug 'prabirshrestha/asyncomplete.vim'
Plug 'prabirshrestha/asyncomplete-lsp.vim'
Plug 'prabirshrestha/asyncomplete-buffer.vim'
Plug 'prabirshrestha/asyncomplete-file.vim'
Plug 'prabirshrestha/asyncomplete-ultisnips.vim'
Plug 'prabirshrestha/asyncomplete-tags.vim'
Plug 'junegunn/vim-easy-align'
Plug 'junegunn/fzf' , { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'preservim/nerdtree', { 'on': 'NERDTreeToggle' }
Plug 'SirVer/ultisnips'
Plug 'honza/vim-snippets'
call plug#end()

" Asyncomplete Setup
let g:asyncomplete_auto_popup = 1
let g:asyncomplete_auto_completeopt = 1
set completeopt=menuone,noinsert,noselect,preview

" Only register sources if they are loaded
if exists('g:asyncomplete_buffer_loaded')
    au User asyncomplete_setup call asyncomplete#register_source(asyncomplete#sources#buffer#get_source_options({
        \ 'name': 'buffer',
        \ 'allowlist': ['*'],
        \ 'priority': 10,
        \ 'completor': function('asyncomplete#sources#buffer#completor')
        \ }))
endif

if exists('g:asyncomplete_file_loaded')
    au User asyncomplete_setup call asyncomplete#register_source(asyncomplete#sources#file#get_source_options({
        \ 'name': 'file',
        \ 'allowlist': ['*'],
        \ 'priority': 10,
        \ 'completor': function('asyncomplete#sources#file#completor')
        \ }))
endif

" Bash Language Server
if executable('bash-language-server')
    augroup LspBash
        autocmd!
        autocmd User lsp_setup call lsp#register_server({
            \ 'name': 'bash-language-server',
            \ 'cmd': {server_info->[&shell, &shellcmdflag, 'bash-language-server start']},
            \ 'allowlist': ['sh', 'bash'],
            \ })
    augroup END
endif

function! s:on_lsp_buffer_enabled() abort
    setlocal omnifunc=lsp#complete
    setlocal signcolumn=yes
    if exists('+tagfunc') | setlocal tagfunc=lsp#tagfunc | endif
    nmap <buffer> gd <plug>(lsp-definition)
    nmap <buffer> gs <plug>(lsp-document-symbol-search)
    nmap <buffer> gS <plug>(lsp-workspace-symbol-search)
    nmap <buffer> gr <plug>(lsp-references)
    nmap <buffer> gi <plug>(lsp-implementation)
    nmap <buffer> gt <plug>(lsp-type-definition)
    nmap <buffer> <leader>rn <plug>(lsp-rename)
    nmap <buffer> [g <plug>(lsp-previous-diagnostic)
    nmap <buffer> ]g <plug>(lsp-next-diagnostic)
    nmap <buffer> K <plug>(lsp-hover)
    nnoremap <buffer> <expr><c-f> lsp#scroll(+4)
    nnoremap <buffer> <expr><c-d> lsp#scroll(-4)
    let g:lsp_format_sync_timeout = 1000
    autocmd! BufWritePre *.sh call execute('LspDocumentFormatSync')
endfunction

" AirLine config
let g:airline_powerline_fonts = 1
let g:airline_detect_paste = 1
let g:airline#extensions#tabline#enabled = 1
let g:airline_theme='term'
if !exists('g:airline_symbols')
    let g:airline_symbols = {}
    let g:airline_left_sep = ''
    let g:airline_left_alt_sep = ''
    let g:airline_right_sep = ''
    let g:airline_right_alt_sep = ''
    let g:airline_symbols.branch = ''
    let g:airline_symbols.readonly = ''
    let g:airline_symbols.linenr = '☰'
    let g:airline_symbols.maxlinenr = ''
    let g:airline_symbols.dirty='⚡'
endif

" fzf styling
let g:fzf_colors =
\ { 'fg':      ['fg', 'Normal'],
  \ 'bg':      ['bg', 'Normal'],
  \ 'hl':      ['hl', 'Comment'],
  \ 'fg+':     ['fg', 'CursorLine', 'CursorColumn', 'Normal'],
  \ 'bg+':     ['bg', 'CursorLine', 'CursorColumn'],
  \ 'hl+':     ['fg', 'Statement'],
  \ 'info':    ['fg', 'PreProc'],
  \ 'border':  ['fg', 'Ignore'],
  \ 'prompt':  ['fg', 'Conditional'],
  \ 'pointer': ['fg', 'Exception'],
  \ 'marker':  ['fg', 'Keyword'],
  \ 'spinner': ['fg', 'Label'],
  \ 'header':  ['fg', 'Comment'] }

autocmd! FileType fzf
autocmd FileType fzf set laststatus=0 noshowmode noruler
  \| autocmd BufLeave <buffer> set laststatus=2 showmode ruler
" }}}
" {{{ statusline
hi User1 ctermbg=red   ctermfg=black  guibg=red   guifg=black

set omnifunc=syntaxcomplete#Complete
inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <cr>    pumvisible() ? asyncomplete#close_popup() : "\<cr>"
imap <c-space> <Plug>(asyncomplete_force_refresh)

filetype plugin indent on
filetype plugin on

function! s:check_back_space() abort
    let col = col('.') - 1
    return !col || getline('.')[col - 1]  =~ '\s'
endfunction

function! StripTrailingWhitespace()
    let _p = getpos(".")
    let _s = (@/ != '') ? @/ : ''
    %s/\s\+$//e
    let @/ = _s
    nohlsearch
    call setpos('.', _p)
endfunction

" Terminal and display settings

if $TERM !=? 'linux'
    set termguicolors
    set list listchars=tab:>>,trail:~
    if !has('nvim') && !($TERM =~? 'xterm' || &term =~? 'xterm')
        let $TERM = 'xterm-256color'
        let &term = 'xterm-256color'
    endif
    if has('multi_byte')
        set listchars=tab:»»,trail:•
        set fillchars=vert:┃ showbreak=↪
    endif
else
    set list listchars=tab:>>,trail:~
endif

if !has('nvim')
    if exists('$TMUX')
        let &t_SI = "\<Esc>Ptmux;\<Esc>\e[5 q\<Esc>\\"
        let &t_SR = "\<Esc>Ptmux;\<Esc>\e[4 q\<Esc>\\"
        let &t_EI = "\<Esc>Ptmux;\<Esc>\e[2 q\<Esc>\\"
    else
        let &t_SI = "\e[6 q"
        let &t_SR = "\e[4 q"
        let &t_EI = "\e[2 q"
    endif
endif

" ------ commands ------
command! Q call <SID>quitbuffer()
command! -nargs=1 B :call <SID>bufferselect("<args>")
command! W execute 'silent w !sudo tee % >/dev/null' | edit!

" ----- Basic keymaps -----
" Fzf stuff
map <C-b> :Buffers<cr>
map <leader>f :Files<cr>
map <leader>l :Lines<cr>

" Redraw the screen to turn off search highlighting
nnoremap <C-X> :nohl<CR><C-X>
" <F2> - Toggle fold all/unfold all
nnoremap <expr> <F2> &foldlevel ? 'zM' : 'zR'
" <F7> - Fix mixed indentation (auto-indent entire file)
map <F7> gg=G<C-o><C-o>
" <Leader>b - Fuzzy buffer select by name pattern
nnoremap <Leader>b :let b:buf = input('Match: ')<Bar>call <SID>bufferselect(b:buf)<CR>
" <C-j/k/l/h> - Navigate between split windows
nnoremap <C-j> <C-W><C-j>
nnoremap <C-k> <C-W><C-k>
nnoremap <C-l> <C-W><C-l>
nnoremap <C-h> <C-W><C-h>
" 0 - Jump to first non-blank character
nnoremap 0 ^
" Y - Yank from cursor to end of line (consistent with C and D)
nnoremap Y y$
" n/N - Center screen after search navigation
nnoremap n nzzzv
nnoremap N Nzzzv
" <Tab> - Auto-indent current line and move down
nnoremap <Tab> ==1j
" >/< - Keep visual selection after indent/outdent
vnoremap > >gv
vnoremap < <gv
" <Leader>nn - Toggle line numbers on/off
nnoremap <silent> <Leader>nn :set number!
" j/k - Move by display lines unless given a count
nmap <buffer><silent><expr>j v:count ? 'j' : 'gj'
nmap <buffer><silent><expr>k v:count ? 'k' : 'gk'
" <Leader>tt - Open terminal
nnoremap <silent> <Leader>tt :terminal<CR>
" <M-j/k> - Move current tab left/right
nnoremap <silent> <M-j> :tabmove -1<CR>
nnoremap <silent> <M-k> :tabmove +1<CR>
" <Leader>te - Create new tab
nnoremap <silent> <Leader>te :tabnew<CR>
" <Leader>n - Next buffer
nnoremap <silent> <Leader>n :bnext<CR>
" <Leader>tf - Jump to first tab
nnoremap <silent> <Leader>tf :tabfirst<CR>
" <Leader>p - Previous buffer
nnoremap <silent> <Leader>p :bprevious<CR>
" <Leader>q - Close current tab and switch to previous
nnoremap <silent> <Leader>q :B<CR>:silent tabclose<CR>gT
" <Leader>tl - Jump to last accessed tab
nnoremap <silent> <Leader>tl :execute "tabn ".g:lasttab<CR>
" <Leader>- - Open new tab with current file's directory
nnoremap <silent> <Leader>- :tabedit <C-R>=expand("%:p:h")<CR><CR>
" _ - Split window horizontally and move to new split
nnoremap _ <C-W>s<C-W><Down>
" | - Split window vertically and move to new split
nnoremap <Bar> <C-W>v<C-W><Right>

" ------ autocmd ------

let g:lasttab = 1
augroup save_last_tab
    autocmd!
    autocmd TabLeave * let g:lasttab = tabpagenr()
augroup END
augroup load_changed_file
    autocmd!
    autocmd FocusGained,BufEnter * if mode() !=? 'c' | checktime | endif
    autocmd FileChangedShellPost * echo "Changes loaded from source file"
augroup END
augroup save_cursor_position
    autocmd!
    autocmd BufReadPost * call setpos(".", getpos("'\""))
augroup END
if $DISPLAY !=? '' && &t_Co == 256
    augroup cursorline
        autocmd!
        autocmd VimEnter,WinEnter,BufWinEnter * setlocal cursorline
        autocmd WinLeave * setlocal nocursorline
    augroup END
endif

" ------ Advanced mappings ------
" <Leader>ss - Strip trailing whitespace from entire file
nnoremap <silent> <Leader>ss :call StripTrailingWhitespace()<CR>

" <Leader>sw - Global replace visually selected text (non-interactive)
vnoremap <Leader>sw "hy
    \ :let b:sub = input('global replacement: ') <Bar>
    \ if b:sub !=? '' <Bar>
    \   let b:rep = substitute(getreg('h'), '/', '\\/', 'g') <Bar>
    \   execute '%s/'.b:rep."/".b:sub.'/g' <Bar>
    \   unlet b:sub b:rep <Bar>
    \ endif <CR>

" <Leader>cw - Interactive replace visually selected text (with confirmation)
vnoremap <Leader>cw "hy
    \ :let b:sub = input('interactive replacement: ') <Bar>
    \ if b:sub !=? '' <Bar>
    \   let b:rep = substitute(getreg('h'), '/', '\\/', 'g') <Bar>
    \   execute '%s/'.b:rep.'/'.b:sub.'/gc' <Bar>
    \   unlet b:sub b:rep <Bar>
    \ endif <CR>

" <leader>r - Open Ranger file chooser
nnoremap <leader>r :<C-U>RangerChooser<CR>

" quit the current buffer and switch to the next
function! <SID>quitbuffer() abort
    let l:bf = bufnr('%')
    let l:pb = bufnr('#')
    if buflisted(l:pb)
        buffer #
    else
        bnext
    endif
    if bufnr('%') == l:bf
        new
    endif
    if buflisted(l:bf)
        execute('bdelete! ' . l:bf)
    endif
endfunction

function! <SID>bufferselect(pattern) abort
    let l:bufcount = bufnr('$')
    let l:currbufnr = 1
    let l:nummatches = 0
    let l:matchingbufnr = 0
    while l:currbufnr <= l:bufcount
        if (bufexists(l:currbufnr))
            let l:currbufname = bufname(l:currbufnr)
            if (match(l:currbufname, a:pattern) > -1)
                echo l:currbufnr.': '.bufname(l:currbufnr)
                let l:nummatches += 1
                let l:matchingbufnr = l:currbufnr
            endif
        endif
        let l:currbufnr += 1
    endwhile
    if (l:nummatches == 1)
        execute ':buffer '.l:matchingbufnr
    elseif (l:nummatches > 1)
        let l:desiredbufnr = input('Enter buffer number: ')
        if (strlen(l:desiredbufnr) != 0)
            execute ':buffer '.l:desiredbufnr
        endif
    else
        echoerr 'No matching buffers'
    endif
endfunction

function! RangerChooser()
    let temp = tempname()
    " The option "--choosefiles" was added in ranger 1.5.1. Use the next line
    " with ranger 1.4.2 through 1.5.0 instead.
    "exec 'silent !ranger --choosefile=' . shellescape(temp)
    if has("gui_running")
        exec 'silent !urxvtc -e ranger --choosefiles=' . shellescape(temp)
    else
        exec 'silent !ranger --choosefiles=' . shellescape(temp)
    endif
    if !filereadable(temp)
        redraw!
        " Nothing to read.
        return
    endif
    let names = readfile(temp)
    if empty(names)
        redraw!
        " Nothing to open.
        return
    endif
    " Edit the first item.
    exec 'edit ' . fnameescape(names[0])
    " Add any remaning items to the arg list/buffer list.
    for name in names[1:]
        exec 'argadd ' . fnameescape(name)
    endfor
    redraw!
endfunction
command! -bar RangerChooser call RangerChooser()

" Auto-strip trailing whitespace on save
autocmd BufWritePre * call StripTrailingWhitespace()
