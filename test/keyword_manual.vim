" Parser and phrase lookup for Appendix A. No network.
let s:root = fnamemodify(expand('<sfile>:p:h'), ':h')
execute 'source' fnameescape(s:root . '/autoload/basicnext.vim')

let s:lines = [
      \ '### END',
      \ '',
      \ 'Only the first word of a closer.',
      \ '',
      \ '### END FUNCTION',
      \ '',
      \ 'Closes a function.',
      \ '',
      \ '### FUNCTION',
      \ '',
      \ 'Declares a function.',
      \ '',
      \ '## Diagnostics',
      \ '',
      \ 'Later.',
      \ ]
let s:entries = basicnext#ParseKeywordManual(s:lines)
call assert_match('Closes a function.', s:entries['END FUNCTION'])
call assert_false(stridx(s:entries['END FUNCTION'], 'Later') >= 0)
call assert_match('Closes a function.', basicnext#PhraseAt('END FUNCTION', 0, s:entries))
call assert_match('Closes a function.', basicnext#PhraseAt('END FUNCTION', 4, s:entries))
call assert_match('Declares a function.', basicnext#PhraseAt('FUNCTION Start', 0, s:entries))

let s:dir = s:root . '/test/cache'
let s:dest = s:dir . '/en/21_keywords.md'
let s:stamp = s:dir . '/keyword-manual-version'
call delete(s:dest)
call assert_equal(0, basicnext#StoreKeywordManual(['not the manual'], s:dest, s:stamp, '0.6.6'))
call assert_equal(0, filereadable(s:dest))
call assert_equal(1, basicnext#StoreKeywordManual(s:lines, s:dest, s:stamp, '0.6.6'))
call assert_equal(1, filereadable(s:dest))
call assert_equal(['0.6.6'], readfile(s:stamp))
call delete(s:dir, 'rf')

if len(v:errors) > 0
  for s:err in v:errors
    echoerr s:err
  endfor
  cquit
endif
quit
