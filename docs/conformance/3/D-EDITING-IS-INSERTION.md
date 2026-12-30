- **D-EDITING-IS-INSERTION — the character of `EDITING ... IS` is a simple insertion symbol.** §2023:13.18.40.3 SR12 calls it
  "a fixed editing sign control symbol", like `CR`, and SR24 permits one such symbol in a picture. Rule 3 of §2023:13.18.40.5
  names it among the simple insertion symbols, like `B` and `/`, and §2023:13.18.40.4 GR7 and GR10 permit it in
  alphanumeric-edited and national-edited pictures, which have no sign. Its text also does not depend on the sign of the
  value. Wise Owl COBOL treats it as a simple insertion symbol: it may be repeated, it may stand beside a sign symbol, and it
  may be used in an alphanumeric-edited or national-edited item. `PIC 99T99T99 EDITING T IS ":"` shows 123456 as `12:34:56`. A
  time or a date with two separators is the plain use of the phrase, and SR24 applied to it would forbid that. The FOR form,
  `EDITING ... FOR NEGATIVE IS` and `FOR POSITIVE IS`, is the sign control symbol.
  <!--maintainers: Pinned by `conformance:wiseowl/cases/13.18.40-PICTURE/editing_is_symbol_repeats_beside_a_sign`; also
  `conformance:cases/13.18.40-PICTURE/pb490_editing_simple_insertion` and `conformance:cases/13.18.40-PICTURE/pb491_editing_variable_width`. -->
