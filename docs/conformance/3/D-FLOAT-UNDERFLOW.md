- **D-FLOAT-UNDERFLOW — A nonzero arithmetic result nearer to zero than the resultant permits (§2002:14.6.4; §2014:14.7.4 GR4 and
  GR5; §2023:14.7.5 GR4).** The editions differ, and so does WiseOwl COBOL. The resultants concerned are those with an exponent, a
  floating-point numeric-edited item or a floating-point usage, and the value concerned is one that the statement's rounding makes zero.
  | Edition | The size error condition exists for | Without a SIZE ERROR phrase |
  | --- | --- | --- |
  | 1985, 2002 | nothing: the only case for a resultant is a result past "the largest value" (§2002:14.6.4) | the item takes zero |
  | 2014 | a floating-point numeric-edited item and FLOAT-BINARY-32 / -64 (GR4); FLOAT-SHORT and FLOAT-LONG too under ARITHMETIC IS STANDARD-DECIMAL or STANDARD-BINARY (GR5) | EC-SIZE-TRUNCATION for the same resultants (§2014:14.7.4 no-phrase rules 5 and 6) |
  | 2023 | every such resultant of a statement with a SIZE ERROR phrase (GR4) | the item takes zero; no-phrase rule 5 sets EC-SIZE-TRUNCATION only while rounding is PROHIBITED |

  Where the condition exists the resultant is unchanged, and with no phrase and no EC-SIZE checking the unchecked store is that of
  A.1 item 70 (§7). At 2023 a NOT ON SIZE ERROR phrase alone is a SIZE ERROR phrase for this test: the condition exists, the phrase is
  not executed, and no exception condition is set. The text leaves two points to the reading: (1) **a fixed-point resultant is never concerned.** `COMPUTE X =
  0.001` into `PIC 9V9` is 0.0 by the TRUNCATION the statement implies, and the test is made "after radix point alignment and any
  applicable rounding", so the value tested is already the zero the item holds; the other reading would make every such statement a size error.
  (2) **A subnormal is a value the binary formats hold**, so only a value the mode rounds to zero is nearer to zero than permitted. A MOVE is
  not an arithmetic statement: its value "is treated as zero" at every edition (§2023:14.9.25.4 GR6d 4 b).
  Pinned by `pb7711_float_underflow_by_edition`, `pb7711_float_underflow_2002`, `pb7711_standard_float_underflow`,
  `pb7711_standard_decimal_underflow` and `pb7711_float_formal_underflow`.
