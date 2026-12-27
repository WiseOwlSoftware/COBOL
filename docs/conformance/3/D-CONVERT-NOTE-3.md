- **D-CONVERT-NOTE-3 — CONVERT — examples b and c of NOTE 3 contradict the rules (§2023:15.19.4).** This entry speaks for
  COBOL-2023, the edition that has the function. A NOTE is not part of the rules, so the rules decide.
  **Example b** gives "A" for `CONVERT (X"41" HEX ANUM)`. `X"41"` is the one character A: one hexadecimal digit, half a byte.
  `§2023:15.19.3 AR4` asks for "a valid string of hexadecimal digits of display or national usage representing complete bytes".
  To accept the example the function would have to look at the way the literal is written, and `X"4142"`, whose content is AB,
  would then have two values: AR4 takes it as the digits of one byte. **Example c** gives "E0" for an item `PIC 111 VALUE B"101"`
  under ANY NAT HEX. The item has no USAGE clause, so it is of usage display and its bytes are 31 30 31; of usage bit it would be
  the bits 101, which are A0. E0 is the bits 111, and `§2023:15.19.4 RV4` pads to a whole national character, four digits.
  **Determination:** both examples are errors of the text. `CONVERT (X"41" HEX ANUM)` is refused (COBOL1514; EC-ARGUMENT-FUNCTION for an
  argument whose content is known at run time), and example c's reference returns 31303100, or A000 for an item of usage bit.
  <!-- maintainers: Code: `ConversionFunctions.Convert`. Witnesses: `conformance:wiseowl/cases/15.19-CONVERT-function/pb9204-convert-one-hexadecimal-digit`
  and `conformance:wiseowl/cases/15.19-CONVERT-function/pb9204_convert_note_3_example_c`. -->
