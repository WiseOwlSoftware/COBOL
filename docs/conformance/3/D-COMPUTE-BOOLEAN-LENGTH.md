- **D-COMPUTE-BOOLEAN-LENGTH — in a boolean COMPUTE a literal does not count toward the length of the value.** "The number of boolean
  positions in the value resulting from the evaluation of boolean-expression-1 is the number of boolean positions in the largest boolean
  item referenced in the expression" (§2023:14.9.8.4 GR3, and §2014:14.9.7.3 GR3 and §2002:14.8.7.3 GR3 in the same words). The general rule
  counts a literal: each operation extends the shorter operand and has the length of the larger (§2023:8.8.2 GR9 and GR10). The two differ
  when a literal is longer than every data item of the expression.
  **Determination:** a boolean item is a data item of category boolean, so a literal is not one, and COMPUTE takes the length its own rule
  gives, at `--std 2002`, `2014` and `2023`. With P2 a PIC 1(2) item of value B"01", `COMPUTE R = P2 B-OR B"10100"` stores B"11", with boolean zeros to
  the right. An identifier that references a slice or a function's value is an item of the length it has when it is evaluated. An expression of
  literals alone references no item, so GR3 gives it no number and it keeps the length of §2023:8.8.2: `COMPUTE R = B"01" B-OR B"10100"` stores
  B"11100". The rule is that of the COMPUTE statement alone. A relation, an EVALUATE subject and an argument of a function, CALL or INVOKE have
  the length of §2023:8.8.2.
  The one place is `BooleanRenderer.NodeAtItemWidth`; witnessed at the three editions by
  `conformance:cases/14.9.8-COMPUTE/pb8441_compute_boolean_literal_length`, and the other uses by
  `conformance:cases/8.8.2-Boolean-expressions/pb8441_boolean_argument_length` and
  `conformance:cases/14.9.13-EVALUATE/pb8444_boolean_subject_length`.
