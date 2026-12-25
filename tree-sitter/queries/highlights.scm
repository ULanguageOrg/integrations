; tree-sitter highlight queries for U
; Used by Neovim, Helix, Zed, Emacs 29+

; Comments
(comment) @comment

; Strings
(string) @string
(string_single) @string
(template_string) @string
(interpolation) @punctuation.special
(template_interpolation) @punctuation.special

; Numbers
(number) @number

; Booleans and constants
(boolean) @constant.builtin
(none) @constant.builtin
(infinity) @constant.builtin
(ellipsis) @punctuation.special

; Types
(primitive_type) @type.builtin
(type_identifier) @type
(modifier) @attribute

; Function declarations
(function_declaration
  name: (identifier) @function.definition)

; Data declarations
(data_declaration
  name: (type_identifier) @type.definition)

; Field declarations
(field_declaration
  name: (identifier) @property.definition)

; Parameters
(parameter
  name: (identifier) @variable.parameter)

; Function calls
(call_expression
  function: (identifier) @function.call)
(call_expression
  function: (member_expression
    (identifier) @function.method.call))

; Member access
(member_expression
  (identifier) @property)

; Keywords — single letter
"f" @keyword.function
"d" @keyword.type
"o" @keyword.import
"r" @keyword.return
"a" @keyword.coroutine
"z" @keyword.directive
"u" @keyword.directive
"c" @keyword.operator
"t" @variable.builtin
"x" @keyword.exception
"e" @keyword.event

; Operators
"=>" @operator
"->" @punctuation.delimiter
"<<" @operator
"::" @operator
".." @operator
"??" @operator
"?" @conditional
"!" @operator
"=" @operator
"+" @operator
"-" @operator
"*" @operator
"/" @operator
"%" @operator
"&" @operator
"|" @operator
"==" @operator
"!=" @operator
"<" @operator
">" @operator
"<=" @operator
">=" @operator

; Punctuation
"(" @punctuation.bracket
")" @punctuation.bracket
"[" @punctuation.bracket
"]" @punctuation.bracket
"{" @punctuation.bracket
"}" @punctuation.bracket
":" @punctuation.delimiter
"," @punctuation.delimiter
"." @punctuation.delimiter

; Identifiers
(identifier) @variable
