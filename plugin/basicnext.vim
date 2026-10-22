" Basic Next plugin
" Language: Basic Next (0.6.5)
" Version: 0.6.6
" Maintainer: Carlos Quintella
" License: Mozilla Public License Version 2.0

if exists('g:loaded_basicnext')
  finish
endif
let g:loaded_basicnext = 1

" Fetch Appendix A (en/21_keywords.md) the first time this plugin is loaded
" for a manual version. A copy that matches the version is left in place.
call basicnext#InstallKeywordManual()

command! -bar BnKeywordManual call basicnext#RefreshKeywordManual()
