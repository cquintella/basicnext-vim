" Basic Next Autoload Helper
" Language: Basic Next (0.6)
" Version: 0.6.6
" Maintainer: Carlos Quintella
" License: Mozilla Public License Version 2.0

let s:cpo_save = &cpo
set cpo&vim

" Canonical Basic Next 0.6 reserved words, types and commands in ALLCAPS
let g:basicnext#keywords = [
      \ 'AND', 'AS', 'ASYNC', 'AWAIT', 'BOOLEAN', 'BYTE', 'CLASS', 'CONST',
      \ 'CONSTRUCTOR', 'CONTINUE', 'DATE', 'DESTRUCTOR', 'DIV', 'EACH', 'ELSE',
      \ 'END', 'EOF', 'EXIT', 'EXPORT', 'EXTENDS', 'FALSE', 'FLOAT', 'FLOAT32',
      \ 'FLOAT64', 'FOR', 'FUNCTION', 'HOST', 'IF', 'IMPLEMENTS', 'IMPORT', 'IN',
      \ 'INPUT', 'INT8', 'INT16', 'INT32', 'INT64', 'INTEGER', 'INTERFACE', 'IS',
      \ 'LEN', 'LET', 'NA', 'NAN', 'INF', 'NEW', 'NOT', 'NULL', 'OR', 'OVERRIDE',
      \ 'PARALLEL', 'POINTER', 'PRINT', 'PRIVATE', 'PROTECTED', 'PUBLIC', 'RELEASE',
      \ 'REPEAT', 'RETURN', 'SELF', 'SHL', 'SHR', 'SIZEOF', 'STATIC', 'STEP',
      \ 'STOP', 'STRING', 'STRUCT', 'SUPER', 'SYSTEM', 'THEN', 'TIME', 'TIMESTAMP',
      \ 'TIMEZONE', 'TO', 'TRUE', 'UINT16', 'UINT32', 'UINT64', 'UNTIL', 'VOID',
      \ 'WEAK', 'WHILE', 'XOR'
      \ ]

let s:kw_dict = {}
for s:w in g:basicnext#keywords
  let s:kw_dict[tolower(s:w)] = s:w
endfor

""
" Omnifunc completion for Basic Next
" Completes keywords in ALLCAPS regardless of typed case
function! basicnext#Complete(findstart, base) abort
  if a:findstart
    let line = getline('.')
    let start = col('.') - 1
    while start > 0 && line[start - 1] =~# '\k'
      let start -= 1
    endwhile
    return start
  else
    let res = []
    let lbase = tolower(a:base)
    for kw in g:basicnext#keywords
      if tolower(kw) =~# '^' . lbase
        call add(res, {'word': kw, 'menu': '[BN]'})
      endif
    endfor
    return res
  endif
endfunction

""
" Setup buffer-local abbreviations to auto-capitalize reserved words when typed
function! basicnext#SetupAutoCaps() abort
  for kw in g:basicnext#keywords
    let lkw = tolower(kw)
    " Do not self-abbreviate if already identical
    if lkw !=# kw
      execute 'silent! iabbrev <buffer> ' . lkw . ' ' . kw
    endif
  endfor
endfunction

""
" Formats a single line of Basic Next code:
" - Uppercases reserved words outside strings and comments
" - Normalizes `END   KEYWORD` to `END KEYWORD`
function! s:FormatLine(line) abort
  let len = strlen(a:line)
  let out = ''
  let i = 0
  let in_string = 0

  while i < len
    let ch = a:line[i]

    " Line comment: rest of the line is unchanged
    if !in_string && ch ==# '/' && i + 1 < len && a:line[i + 1] ==# '/'
      let out .= strpart(a:line, i)
      break
    endif

    " String literal handling
    if ch ==# '"'
      if in_string
        " Check for escaped quote \"
        let backslashes = 0
        let k = i - 1
        while k >= 0 && a:line[k] ==# '\'
          let backslashes += 1
          let k -= 1
        endwhile
        if backslashes % 2 == 0
          let in_string = 0
        endif
      else
        let in_string = 1
      endif
      let out .= ch
      let i += 1
      continue
    endif

    if in_string
      let out .= ch
      let i += 1
      continue
    endif

    " Word extraction outside strings
    if ch =~# '[a-zA-Z_]'
      let start = i
      while i < len && a:line[i] =~# '[a-zA-Z0-9_]'
        let i += 1
      endwhile
      let word = strpart(a:line, start, i - start)
      let lword = tolower(word)

      " If this is an 'END' word, check if followed by block keyword
      if lword ==# 'end'
        " Look ahead for whitespace and next word
        let j = i
        while j < len && a:line[j] =~# '[ \t]'
          let j += 1
        endwhile
        if j > i && j < len && a:line[j] =~# '[a-zA-Z_]'
          let nstart = j
          while j < len && a:line[j] =~# '[a-zA-Z0-9_]'
            let j += 1
          endwhile
          let next_word = strpart(a:line, nstart, j - nstart)
          let lnext = tolower(next_word)
          if has_key(s:kw_dict, lnext)
            let out .= 'END ' . s:kw_dict[lnext]
            let i = j
            continue
          endif
        endif
      endif

      if has_key(s:kw_dict, lword)
        let out .= s:kw_dict[lword]
      else
        let out .= word
      endif
      continue
    endif

    let out .= ch
    let i += 1
  endwhile

  return out
endfunction

""
" Format the buffer or range:
" - Uppercases keywords outside comments and strings
" - Normalizes block closers
" - Reindents code cleanly
function! basicnext#Format() abort
  let view = winsaveview()
  let total = line('$')

  let lines = []
  for lnum in range(1, total)
    call add(lines, s:FormatLine(getline(lnum)))
  endfor
  call setline(1, lines)

  " Reindent whole buffer using indent/basicnext.vim
  silent! normal! gg=G

  call winrestview(view)
endfunction

""
" Formatexpr hook for Vim's 'gq' operator
function! basicnext#FormatExpr() abort
  if mode() =~# '[iR]'
    return 1
  endif
  let start = v:lnum
  let end = v:lnum + v:count - 1

  let lines = []
  for lnum in range(start, end)
    call add(lines, s:FormatLine(getline(lnum)))
  endfor
  call setline(start, lines)

  " Reindent the formatted range
  execute 'silent! ' . start . ',' . end . 'normal! =='
  return 0
endfunction

" Appendix A of the tutorial book. One file, fetched once per manual version.
let s:keyword_manual_file = 'en/21_keywords.md'
let s:keyword_manual_url = 'https://raw.githubusercontent.com/cquintella/basicnext-book/main/en/21_keywords.md'
let s:keyword_manual_version = '0.6.6'
let s:keyword_manual_marker = '### END FUNCTION'
let s:keyword_manual_max_bytes = 1048576
let s:keyword_manual_timeout = '15'

function! s:CacheDir() abort
  if has('nvim') && exists('*stdpath')
    return stdpath('cache') . '/basicnext'
  endif
  if !empty($XDG_CACHE_HOME)
    return $XDG_CACHE_HOME . '/basicnext'
  endif
  return expand('~/.cache') . '/basicnext'
endfunction

function! s:ManualPath() abort
  return s:CacheDir() . '/' . s:keyword_manual_file
endfunction

function! s:StampPath() abort
  return s:CacheDir() . '/keyword-manual-version'
endfunction

function! s:StoreEntry(entries, heading, body) abort
  if a:heading ==# ''
    return
  endif
  let text = trim(join(a:body, "\n"))
  if text ==# ''
    return
  endif
  let a:entries[toupper(a:heading)] = '### ' . a:heading . "\n\n" . text
endfunction

""
" Parse Appendix A into a dictionary keyed by the heading, uppercase.
" A heading of two words (`END FUNCTION`) is one key.
function! basicnext#ParseKeywordManual(lines) abort
  let entries = {}
  let heading = ''
  let body = []
  for line in a:lines
    if line =~# '^### .\+'
      call s:StoreEntry(entries, heading, body)
      let heading = trim(strpart(line, 4))
      let body = []
    elseif heading !=# '' && (line =~# '^#\{1,2} ' || trim(line) ==# '---')
      call s:StoreEntry(entries, heading, body)
      let heading = ''
      let body = []
    elseif heading !=# ''
      call add(body, line)
    endif
  endfor
  call s:StoreEntry(entries, heading, body)
  return entries
endfunction

function! s:WordAt(line, index) abort
  let len = strlen(a:line)
  let i = a:index
  if i > 0 && (i >= len || a:line[i] !~# '[A-Za-z0-9]') && a:line[i - 1] =~# '[A-Za-z0-9]'
    let i -= 1
  endif
  if i < 0 || i >= len || a:line[i] !~# '[A-Za-z0-9]'
    return {}
  endif
  let start = i
  while start > 0 && a:line[start - 1] =~# '[A-Za-z0-9]'
    let start -= 1
  endwhile
  let end = i + 1
  while end < len && a:line[end] =~# '[A-Za-z0-9]'
    let end += 1
  endwhile
  return {'text': strpart(a:line, start, end - start), 'start': start, 'end': end}
endfunction

function! s:WordFrom(line, index) abort
  let len = strlen(a:line)
  let i = a:index
  while i < len && a:line[i] =~# '\s'
    let i += 1
  endwhile
  if i >= len
    return {}
  endif
  return s:WordAt(a:line, i)
endfunction

function! s:WordBefore(line, index) abort
  let i = a:index
  while i > 0 && a:line[i - 1] =~# '\s'
    let i -= 1
  endwhile
  if i == 0
    return {}
  endif
  return s:WordAt(a:line, i - 1)
endfunction

""
" Entry for the word at the 0-based column. A grammar pair wins over either word.
function! basicnext#PhraseAt(line, col, entries) abort
  let word = s:WordAt(a:line, a:col)
  if empty(word) || empty(a:entries)
    return ''
  endif
  let next = s:WordFrom(a:line, word.end)
  if !empty(next)
    let ahead = toupper(word.text . ' ' . next.text)
    if has_key(a:entries, ahead)
      return a:entries[ahead]
    endif
  endif
  let previous = s:WordBefore(a:line, word.start)
  if !empty(previous)
    let behind = toupper(previous.text . ' ' . word.text)
    if has_key(a:entries, behind)
      return a:entries[behind]
    endif
  endif
  let key = toupper(word.text)
  if has_key(a:entries, key)
    return a:entries[key]
  endif
  return ''
endfunction

function! s:LoadEntries() abort
  if exists('s:entries')
    return s:entries
  endif
  let path = s:ManualPath()
  let lines = filereadable(path) ? readfile(path) : []
  let s:entries = basicnext#ParseKeywordManual(lines)
  return s:entries
endfunction

""
" Write the manual only when it is Appendix A. Returns 1 when the file is kept.
function! basicnext#StoreKeywordManual(lines, dest, stamp, version) abort
  if stridx(join(a:lines, "\n"), s:keyword_manual_marker) < 0
    return 0
  endif
  call mkdir(fnamemodify(a:dest, ':h'), 'p')
  call writefile(a:lines, a:dest)
  call writefile([a:version], a:stamp)
  unlet! s:entries
  return 1
endfunction

function! s:AcceptDownload(tmp, dest, stamp, version) abort
  if !filereadable(a:tmp)
    return
  endif
  let lines = readfile(a:tmp)
  call delete(a:tmp)
  call basicnext#StoreKeywordManual(lines, a:dest, a:stamp, a:version)
endfunction

function! s:OnNvimExit(tmp, dest, stamp, version, id, status, event) abort
  if a:status == 0
    call s:AcceptDownload(a:tmp, a:dest, a:stamp, a:version)
  else
    call delete(a:tmp)
  endif
endfunction

function! s:OnVimExit(tmp, dest, stamp, version, job, status) abort
  if a:status == 0
    call s:AcceptDownload(a:tmp, a:dest, a:stamp, a:version)
  else
    call delete(a:tmp)
  endif
endfunction

""
" Fetch en/21_keywords.md once per manual version. A later Vim start reuses the copy.
function! basicnext#InstallKeywordManual() abort
  if get(g:, 'basicnext_keyword_manual', 1) == 0
    return
  endif
  if get(s:, 'download_started', 0)
    return
  endif
  let dest = s:ManualPath()
  let stamp = s:StampPath()
  if filereadable(dest) && filereadable(stamp)
    let current = readfile(stamp)
    if len(current) > 0 && current[0] ==# s:keyword_manual_version
      return
    endif
  endif
  if !executable('curl')
    return
  endif
  let url = get(g:, 'basicnext_keyword_manual_url', '')
  if url ==# ''
    let url = s:keyword_manual_url
  endif
  if url !~# '^https://'
    return
  endif
  let s:download_started = 1
  call mkdir(fnamemodify(dest, ':h'), 'p')
  let tmp = dest . '.download'
  let cmd = ['curl', '-fsSL', '--max-time', s:keyword_manual_timeout,
        \ '--max-filesize', string(s:keyword_manual_max_bytes), '-o', tmp, url]
  if has('nvim')
    call jobstart(cmd, {'on_exit': function('s:OnNvimExit', [tmp, dest, stamp, s:keyword_manual_version])})
  elseif exists('*job_start')
    call job_start(cmd, {'exit_cb': function('s:OnVimExit', [tmp, dest, stamp, s:keyword_manual_version])})
  else
    call system(cmd)
    if v:shell_error == 0
      call s:AcceptDownload(tmp, dest, stamp, s:keyword_manual_version)
    else
      call delete(tmp)
    endif
  endif
endfunction

""
" Drop the cached copy and fetch Appendix A again.
function! basicnext#RefreshKeywordManual() abort
  call delete(s:StampPath())
  let s:download_started = 0
  unlet! s:entries
  call basicnext#InstallKeywordManual()
endfunction

""
" Manual text for the word under the cursor. A pair such as END FUNCTION is one entry.
function! basicnext#KeywordText() abort
  return basicnext#PhraseAt(getline('.'), col('.') - 1, s:LoadEntries())
endfunction

""
" Manual text for the word under the mouse. Uses v:beval_lnum and v:beval_col.
function! basicnext#Balloon() abort
  return basicnext#PhraseAt(getline(v:beval_lnum), v:beval_col - 1, s:LoadEntries())
endfunction

function! s:ShowNvim(lines) abort
  if exists('s:float_buf') && bufexists(s:float_buf)
    silent! call nvim_buf_delete(s:float_buf, {'force': v:true})
  endif
  let s:float_buf = nvim_create_buf(v:false, v:true)
  call nvim_buf_set_lines(s:float_buf, 0, -1, v:true, a:lines)
  let width = 72
  let height = len(a:lines)
  if height > 16
    let height = 16
  endif
  let s:float_win = nvim_open_win(s:float_buf, v:false, {
        \ 'relative': 'cursor',
        \ 'width': width,
        \ 'height': height,
        \ 'row': 1,
        \ 'col': 0,
        \ 'style': 'minimal',
        \ 'border': 'rounded',
        \ })
endfunction

function! s:ShowScratch(lines) abort
  silent keepalt botright 12new
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted
  silent file [Basic\ Next]
  call setline(1, a:lines)
  setlocal nomodifiable
  nnoremap <buffer> <silent> q :close<CR>
endfunction

function! s:ShowLines(lines) abort
  if exists('*popup_atcursor')
    call popup_atcursor(a:lines, {
          \ 'title': ' Basic Next ',
          \ 'padding': [0, 1, 0, 1],
          \ 'border': [],
          \ 'close': 'button',
          \ 'maxwidth': 80,
          \ 'maxheight': 20,
          \ })
    return
  endif
  if has('nvim') && exists('*nvim_open_win')
    try
      call s:ShowNvim(a:lines)
    catch
      call s:ShowScratch(a:lines)
    endtry
    return
  endif
  call s:ShowScratch(a:lines)
endfunction

""
" Show the manual entry for the keyword under the cursor. Bound to K.
function! basicnext#KeywordHelp() abort
  let entry = basicnext#KeywordText()
  if entry ==# ''
    return
  endif
  call s:ShowLines(split(entry, "\n", 1))
endfunction

let &cpo = s:cpo_save
unlet s:cpo_save
