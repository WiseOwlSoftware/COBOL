- **D-INS6 — the size of a signed item with SIGN SEPARATE in the size rules of INSPECT (§1985:VI.6.18.3 SR7, SR8 and SR9, §1985:VI.6.18.4
  GR3 c)).** COBOL-85 asks at compile time that the operand after BY has the size of the one before it, that the operand of CHARACTERS BY
  has one character, and that the two operands of CONVERTING have one size. The separate sign is counted in the size of the item
  (§1985:VI.5.12.4 GR6 b)), yet INSPECT uses each signed item "as though it had been moved to an unsigned numeric data item with length equal to
  the length of the signed item excluding any separate sign position". **Determination:** the size rules compare the operands as INSPECT uses
  them, so a separate sign is not counted: an item described `PIC S9(3) SIGN TRAILING SEPARATE` has three characters, `REPLACING ALL S BY "xyz"` is
  accepted, and a literal of four characters is refused (COBOL0846). With the sign counted, the
  one accepted literal would have a size the replaced characters never have, and the statement would replace nothing. A reference modification
  of the item counts the characters it names, the sign's among them. From COBOL-2002 on the sizes of data items are compared at run time, by the same
  digits. <!-- maintainers: Code site: `InspectRules.InspectedWidth`; pinned by
  `conformance:wiseowl/cases/VI.6.18@1985-INSPECT-STATEMENT/inspect-separate-sign-sizes-85`. -->
