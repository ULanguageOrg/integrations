" Vim syntax file for U programming language
" Language: U
" Maintainer: ULanguage <hello@ulanguage.org>
" Latest Revision: 2026-12-25

if exists("b:current_syntax")
  finish
endif

" Keywords (single-letter declarations at line start)
syn match uFunction   /^\s*\(a\s\+\)\?\(z\s\+\)\?\(u\s\+\)\?f\s/ contains=uAsync,uComptime,uAI
syn match uData       /^\s*d\s/
syn match uImport     /^\s*o\s/

syn match uAsync      /\<a\>/ contained
syn match uComptime   /\<z\>/ contained
syn match uAI         /\<u\>/ contained

" Return, this, copy, exception, event, infinity
syn match uReturn     /\<r\>\s*=>/
syn match uThis       /\<t\>\./
syn match uCopy       /\<c\>\(+R\)\?/
syn match uException  /\<x\>\s*[A-Z.]/
syn match uEvent      /\<e\>(/
syn match uInfinity   /\<w\>/

" Types
syn keyword uPrimitiveType I U N S L B D Q R Tree
syn keyword uWidthType I8 I16 I32 I64 U8 U16 U32 U64 R32 R64
syn match uClassType  /\<[A-Z][a-zA-Z0-9_]*\>/

" Modifiers
syn match uModifier   /+[MEDRNAVG]/

" Constants
syn keyword uConstant none true false

" Operators
syn match uOperator   /=>\|->/
syn match uOperator   /<<\|>>\|::\|\.\.\|??\|[+\-*\/%&|!=<>]/
syn match uGuard      /\s\?\s/

" Strings
syn region uString start=/"/ end=/"/ contains=uEscape,uInterp
syn region uStringSingle start=/'/ end=/'/
syn region uTemplate start=/`/ end=/`/ contains=uTemplateInterp

syn match uEscape     /\\[nrt\\"0]/ contained
syn region uInterp    start=/{{/ end=/}}/ contained contains=TOP
syn region uTemplateInterp start=/\${/ end=/}/ contained contains=TOP

" Numbers
syn match uNumber     /\<0x[0-9a-fA-F_]\+\>/
syn match uNumber     /\<0b[01_]\+\>/
syn match uNumber     /\<[0-9][0-9_]*\(\.[0-9][0-9_]*\)\?\([eE][+-]\?[0-9_]\+\)\?\>/

" Comments
syn match uDocComment /\/\/\/.*/
syn match uComment    /\/\/.*/

" Doc tags
syn match uDocTag     /@\(intent\|constraint\|perf\|example\|security\|generated\|param\|return\|throws\)/ contained containedin=uDocComment

" Highlighting
hi def link uFunction    Keyword
hi def link uData        Keyword
hi def link uImport      Include
hi def link uAsync       Keyword
hi def link uComptime    Keyword
hi def link uAI          Keyword
hi def link uReturn      Keyword
hi def link uThis        Special
hi def link uCopy        Keyword
hi def link uException   Exception
hi def link uEvent       Keyword
hi def link uInfinity    Constant

hi def link uPrimitiveType  Type
hi def link uWidthType      Type
hi def link uClassType      Type
hi def link uModifier       StorageClass

hi def link uConstant    Constant
hi def link uOperator    Operator
hi def link uGuard       Conditional

hi def link uString      String
hi def link uStringSingle String
hi def link uTemplate    String
hi def link uEscape      SpecialChar
hi def link uInterp      Special
hi def link uTemplateInterp Special

hi def link uNumber      Number

hi def link uComment     Comment
hi def link uDocComment  SpecialComment
hi def link uDocTag      Tag

let b:current_syntax = "u"
