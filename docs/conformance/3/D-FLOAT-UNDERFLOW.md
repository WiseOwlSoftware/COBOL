- **D-FLOAT-UNDERFLOW — A nonzero arithmetic result nearer to zero than the resultant permits (§2002:14.6.4; §2014:14.7.4 GR4 and
  GR5; §2023:14.7.5 GR4).** The editions differ, and so does Wise Owl COBOL. The resultants concerned are those with an exponent, a
  floating-point numeric-edited item or a floating-point usage, and the value concerned is one that the statement's rounding makes zero.
  | Edition | The size error condition exists for | Without a SIZE ERROR phrase |
  | --- | --- | --- |
  | 1985, 2002 | nothing: the only case for a resultant is a result past "the largest value" (§2002:14.6.4) | the item takes zero |
  | 2014 | a floating-point numeric-edited item and FLOAT-BINARY-32 / -64 (GR4); FLOAT-SHORT and FLOAT-LONG too under ARITHMETIC IS STANDARD-DECIMAL or STANDARD-BINARY (GR5) | EC-SIZE-TRUNCATION for the same resultants (§2014:14.7.4 no-phrase rules 5 and 6) |
  | 2023 | every such resultant of a statement with a SIZE ERROR phrase (GR4) | the item takes zero; no-phrase rule 5 sets EC-SIZE-TRUNCATION only while rounding is PROHIBITED |

  Where the condition exists the resultant is unchanged, and with no phrase and no EC-SIZE checking the unchecked store is that of
  A.1 item 70 (§7). At 2023 a NOT ON SIZE ERROR phrase alone is a SIZE ERROR phrase for this test: the condition exists, the phrase is
  not executed, and no exception condition is set. The text leaves two points to the reading: (1) **a fixed-point resultant is concerned only while
  rounding is PROHIBITED.** `COMPUTE X = 0.001` into `PIC 9V9` is 0.0 by the TRUNCATION the statement implies (§2014:14.7.3.2 GR10), and the test
  is made "after radix point alignment and any applicable rounding", so the value tested is already the zero the item holds. Under ROUNDED MODE
  IS PROHIBITED no rounding makes it zero: the condition exists (§2014:14.7.3.2 GR7 and 14.7.4 GR5) and the item is unchanged. The other
  reading of 2014 tests the value before the statement's rounding, and makes a size error of every such statement in standard-binary or
  standard-decimal arithmetic, the two modes of GR5. The 2023 text gives the no-phrase condition to PROHIBITED alone, and its annex says this "was
  already implied" though the older text "partially contradicted" it, so a portable program relies on neither answer at 2014. GR4 is read
  otherwise for a resultant with an exponent, because the alignment differs: that of a fixed-point item truncates "on either end"
  (§2014:14.6.8.1 GR4), and the rules of the floating-point items (§2014:14.6.8.2 and 14.6.8.3) cut no value to zero, so the value tested is
  the nonzero one.
  (2) **A subnormal is a value the binary formats hold**, so only a value the mode rounds to zero is nearer to zero than permitted. A MOVE is
  not an arithmetic statement: its value "is treated as zero" at every edition (§2023:14.9.25.4 GR6d 4 b).
  <!-- maintainers: Pinned by `pb7711_float_underflow_by_edition`, `pb7711_float_underflow_2002`, `pb7711_standard_float_underflow`,
  `pb7711_standard_decimal_underflow` and `pb7711_float_formal_underflow`. -->
