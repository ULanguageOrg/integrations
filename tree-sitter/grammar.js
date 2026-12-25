// tree-sitter grammar for the U programming language
// Used by: Neovim, Helix, Zed, Emacs 29+, GitHub code navigation

module.exports = grammar({
  name: 'u',
  extras: $ => [/\s/, $.comment],
  externals: $ => [$.indent, $.dedent, $.newline],

  rules: {
    source_file: $ => repeat($._statement),

    _statement: $ => choice(
      $.function_declaration,
      $.data_declaration,
      $.import_statement,
      $.assignment,
      $.return_statement,
      $.guard_statement,
      $.expression_statement,
      $.patch_statement,
      $.throw_statement,
    ),

    // Declarations
    function_declaration: $ => seq(
      optional(choice('a', seq('a', 'f'))),
      optional('z'),
      optional('u'),
      'f',
      field('name', $.identifier),
      '(',
      optional(field('parameters', $.parameter_list)),
      ')',
      optional(seq('->', field('return_type', $.type))),
      optional(seq('!', field('error_type', $.type))),
      $.indent,
      field('body', $.block),
      $.dedent,
    ),

    data_declaration: $ => seq(
      'd',
      field('name', $.type_identifier),
      optional(seq(':', field('parent', $.type_identifier))),
      $.indent,
      field('body', repeat($.field_declaration)),
      $.dedent,
    ),

    import_statement: $ => seq(
      'o',
      choice(
        field('path', $.string),
        seq(field('name', $.type_identifier), 'from', field('path', $.string)),
      ),
    ),

    // Parameters
    parameter_list: $ => commaSep1($.parameter),
    parameter: $ => seq(
      field('name', $.identifier),
      ':',
      field('type', $.type),
      repeat($.modifier),
    ),

    field_declaration: $ => seq(
      field('name', $.identifier),
      ':',
      field('type', $.type),
      repeat($.modifier),
    ),

    // Types
    type: $ => choice(
      $.primitive_type,
      $.type_identifier,
      $.list_type,
      $.map_type,
      $.nullable_type,
    ),

    primitive_type: $ => choice(
      'I', 'U', 'N', 'S', 'L', 'B', 'D', 'Q', 'R',
      'I8', 'I16', 'I32', 'I64',
      'U8', 'U16', 'U32', 'U64',
      'R32', 'R64',
      'Tree',
    ),

    type_identifier: $ => /[A-Z][a-zA-Z0-9_]*/,

    list_type: $ => seq('[', $.type, ']'),
    map_type: $ => seq('{', $.type, ':', $.type, '}'),
    nullable_type: $ => seq($.type, '+N'),

    modifier: $ => /\+[MEDRNAVG]/,

    // Statements
    return_statement: $ => seq('r', '=>', $._expression),
    guard_statement: $ => seq($._expression, '?', $._statement),
    assignment: $ => seq(field('left', $.identifier), '=', field('right', $._expression)),
    expression_statement: $ => $._expression,
    patch_statement: $ => seq($._expression, '<<', $.object_literal),
    throw_statement: $ => seq('x', $._expression),

    // Expressions
    _expression: $ => choice(
      $.binary_expression,
      $.unary_expression,
      $.ternary_expression,
      $.call_expression,
      $.member_expression,
      $.index_expression,
      $.lambda,
      $.copy_expression,
      $.narrowing_expression,
      $.null_coalesce,
      $.range,
      $.identifier,
      $.type_identifier,
      $.number,
      $.string,
      $.string_single,
      $.template_string,
      $.boolean,
      $.none,
      $.infinity,
      $.list_literal,
      $.object_literal,
      $.ellipsis,
      $.parenthesized_expression,
    ),

    binary_expression: $ => choice(
      ...[['+', 8], ['-', 8], ['*', 9], ['/', 9], ['%', 9],
       ['==', 5], ['!=', 5], ['<', 6], ['>', 6], ['<=', 6], ['>=', 6],
       ['&', 3], ['|', 2]].map(([op, prec]) =>
        prec.left(prec, seq($._expression, op, $._expression))
      ),
    ),

    unary_expression: $ => prec.right(10, seq('!', $._expression)),
    ternary_expression: $ => prec.right(1, seq($._expression, '?', $._expression, '!', $._expression)),
    null_coalesce: $ => prec.left(4, seq($._expression, '??', $._expression)),
    copy_expression: $ => prec.right(10, seq('c', optional('+R'), $._expression)),
    narrowing_expression: $ => prec.left(7, seq($._expression, '::', $.type)),

    call_expression: $ => prec.left(11, seq(
      field('function', $._expression),
      '(', optional(commaSep1($._expression)), ')',
    )),

    member_expression: $ => prec.left(11, seq($._expression, '.', $.identifier)),
    index_expression: $ => prec.left(11, seq($._expression, '[', $._expression, ']')),

    lambda: $ => seq(
      choice(
        seq('(', optional(commaSep1($.parameter)), ')', '=>'),
        seq($.identifier, '=>'),
      ),
      $._expression,
    ),

    range: $ => seq('[', $._expression, '..', $._expression, ']'),

    parenthesized_expression: $ => seq('(', $._expression, ')'),
    list_literal: $ => seq('[', optional(commaSep1($._expression)), ']'),
    object_literal: $ => seq('{', optional(commaSep1($.object_field)), '}'),
    object_field: $ => seq($.identifier, ':', $._expression),

    // Terminals
    identifier: $ => /[a-z_][a-zA-Z0-9_]*/,
    number: $ => choice(
      /0x[0-9a-fA-F_]+/,
      /0b[01_]+/,
      /[0-9][0-9_]*\.[0-9][0-9_]*([eE][+-]?[0-9_]+)?/,
      /[0-9][0-9_]*/,
    ),

    string: $ => seq('"', repeat(choice(/[^"\\{]+/, /\\[nrt\\"0]/, $.interpolation)), '"'),
    string_single: $ => seq("'", /[^'\\]*/, "'"),
    template_string: $ => seq('`', repeat(choice(/[^`$]+/, $.template_interpolation)), '`'),
    interpolation: $ => seq('{{', $._expression, '}}'),
    template_interpolation: $ => seq('${', $._expression, '}'),

    boolean: $ => choice('true', 'false'),
    none: $ => 'none',
    infinity: $ => 'w',
    ellipsis: $ => '...',

    block: $ => repeat1($._statement),

    comment: $ => choice(
      seq('///', /.*/),
      seq('//', /.*/),
    ),
  },
});

function commaSep1(rule) {
  return seq(rule, repeat(seq(',', rule)));
}
