- **D-ARGEXPR — a keyword-less `N + 1` in a CALL, INVOKE or inline-invocation argument list is ONE argument
  (decision R59).** A USING list is juxtaposition, so `USING N + 1` has two grammatical
  readings: the ONE arithmetic-expression-1 argument, or the two arguments `N` and a unary `+ 1`. The format answers
  it: CALL Format 2 (§2023:14.9.4.2) and INVOKE (§2023:14.9.23.2) print `arithmetic-expression-1` and `boolean-expression-1`
  under an OPTIONAL `[ BY CONTENT ]`, and CALL SR20 forbids omitting BY CONTENT only "when identifier-4 is an
  identifier that is permitted as a receiving operand" (`cite.py --check 14.9.4.3 "BY CONTENT shall not be omitted
  when identifier-4 is an identifier that is permitted as a receiving operand"` → OK 20); SR17 makes every identifier
  in it a sending operand. The tie between a sign and an operator is broken by the
  characters: a sign "shall appear as the leftmost character of the literal" (§2023:8.3.3.3.2 SR2) and an arithmetic operator is
  "preceded by a space and followed by a space" (§2023:8.7.1). So a `+` or `-` with a space on each side is the BINARY operator, and
  one that follows a separator and touches the digits after it is the sign of a literal, which begins the next argument, as it does in
  a function's argument list, a subscript list and the operands of DISPLAY and ADD. **Determination:** an argument is the
  LONGEST arithmetic expression that starts at it — `USING N + 1`, `USING N - 1`, `USING 5 + 1`, `USING BY CONTENT N + 1` and
  `O :: "M" (N + 1)` are each one argument, and so is `USING - 20` or `USING - 20 + 1`, whose separated sign is the unary operator of §2023:8.8.1.1, evaluated before the call and passed BY CONTENT (§2023:14.9.4.4 GR9a 2,
  §2023:14.9.23.4 GR6a.2; an argument that is a SOLE identifier or literal stays an identifier or literal
  (§2023:14.9.4.4 GR8). `USING N -1`, `USING N, -1` and `USING 5 -1` are two arguments each, N or 5 and the literal -1, and so is `USING BY CONTENT N -1`;
  `USING (N -1)` is one operand whose operator lacks its space, which COBOL2993 refuses (`N (+ 1)` is N subscripted; where N is no table element, on which §2023:8.4.2.3.3 SR2 permits no subscript, the parenthesis begins the next argument).
  Implemented in the lexer (the argument list of a USING phrase is an operand list, `CobolLexerBase.InOperandList`, where a sign that
  touches its digits is part of the literal's token) and in the grammar (no bare `dataReference` arm in `callArgument` / `callByContent` / `invokeArgument`, and
  `{!numericExpressionAhead()}?` on the literal arms), with the binders recovering the sole identifier;
  pinned by `conformance:cases/14.9.4-CALL/pb130_call_format2_bare` and `conformance:cases/14.9.23-INVOKE/pb1135_invoke_keywordless_expression_argument`
  and `conformance:cases/14.9.23-INVOKE/pb8442_argument_unary_operator_literal`
  and `conformance:cases/14.9.4-CALL/pb9850_signed_literal_argument`.
