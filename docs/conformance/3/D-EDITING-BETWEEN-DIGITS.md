- **D-EDITING-BETWEEN-DIGITS — Character-1 of the EDITING phrase between the digit positions of a numeric-edited item (§2023:13.18.40.6, the sentence after Table 10; §2023:13.18.40.5 GR3).** Wise Owl COBOL accepts an IS-form character-1 anywhere among the
  symbols of a numeric-edited item (`PIC 99T99 EDITING T IS ":"` holding 1234 is `12:34`), although that sentence gives
  'es' "the same precedence as the 'cs' symbol in the column and row of non-floating insertion symbols", which stands
  only first or second and last or penultimate, because GR3 makes this form a simple insertion symbol like `B`, `0` and `/`, because
  §2023:13.18.40.4 GR7 and GR10 build items in which no cell of Table 10 lets 'cs' stand beside `A`, `X` or `N`, and
  because the sentence reads naturally of the FOR form alone, the extended editing sign control symbol, to which
  Wise Owl COBOL applies it. A program that must be portable writes the IS form only at an end of the character-string.
  <!-- maintainers: Witness: `conformance:cases/13.18.40-PICTURE/editing_character_1_between_digits_2023`. -->
