- **D-EDIT-SIGN-ZERO — The editing sign of a value the store truncates to zero (§2023:13.18.40.5 GR5, §2023:14.9.25.4 GR6, §2023:14.6.8.2 GR5; owner decision).** An editing sign control symbol (the fixed `+`, `-`, `CR`, `DB`, the floating `+` and
  `-`, and a PICTURE EDITING character-1 under a FOR phrase) shows the Table 8/Table 9 column for "the value of the data
  item", whose first column is "Positive or zero value", and the data item holds the value AFTER alignment and
  truncation (§2023:14.6.8.2 GR5, for a numeric-edited receiver: "further alignment, zero fill or truncation, and transfer of
  digits take place as described in the general rules and editing rules in 13.18.40"). So `MOVE -0.001 TO PIC -9.99`
  stores zero and prints ` 0.00` (`+0.00` for `PIC +9.99`, `0.00  ` for `PIC 9.99CR`), and `MOVE -100 TO PIC -99`, whose
  high-order digit truncates, prints ` 00` (§2023:8.8.4.2.4 says the same of comparisons: "Zero is considered a unique value
  regardless of the sign"). The sign is decided
  ONCE per edit, from the digit string the receiver holds (`CobolEdit.Render`), and the format-2 locale editor
  (`CobolLocaleEdit.Format`, GR18 `+`) reads the same stored value. GnuCOBOL 3.2 agrees for the edited receiver
  (`cob_move_display_to_edited` guards every `-`, CR and DB with `neg && !is_zero`, `is_zero` taken from the digits that
  land in the picture). The editing sign follows the stored value at every edition: the 1985 PICTURE clause's editing sign
  table heads the same first column `DATA ITEM POSITIVE OR ZERO`, and a negative zero's value is zero. A signed NUMERIC receiver is the adjacent case,
  and its sign is the SENDER's at every edition: §1985:VI.6.19.4 GR4b.1 and §2002:14.8.24.3 GR4b.1 place "the sign of the
  sending operand", and §2014:14.9.24.3 GR6d.2.a and §2023:14.9.25.4 GR6d.2.a represent "the sign of the numeric value", the
  value that enters "Alignment of the numeric value by decimal point, any necessary zero filling, any truncation of digits"
  and not its result. So `MOVE -100 TO PIC S9(2)` stores a NEGATIVE zero (`-00`; DESIGN-data-model §2.1.1) in a signed USAGE
  DISPLAY (or NATIONAL) receiver, whose sign is a character apart from its digits, as GnuCOBOL does. **Implementor's choices:** a
  signed BINARY, PACKED-DECIMAL or floating-point receiver stores the value's sign: this implementation represents the
  algebraic sign of those usages as the value's sign (§1985:VI.5.14.4 GR9 and §2023:13.18.60.4 GR11 leave "the representation
  of any algebraic sign" to the implementor), so a zero moved into one is positive, and so is that zero moved on. A numeric
  literal written `-0` is a positive zero: a literal's value is "the algebraic quantity represented by the characters"
  (§2023:8.3.3.3.2 GR4), and no edition says whether a minus written before a zero is a sign to carry. An
  arithmetic statement stores a value, and no edition gives a zero result a sign: it is stored positive. Pinned by
  `conformance:wiseowl/cases/14.9.25-MOVE/pb8560_sign_of_zero_choices` (from 85).
  Witnesses: `conformance:cases/13.18.40.5-Editing-rules/pb3664_edited_sign_stored_value`, `CobolEditStoredSignTests`,
  `conformance:cases/VI.6.19@1985-MOVE-STATEMENT/pb5852_move_sign_of_sending_operand` (1985),
  `conformance:cases/14.8.24@2002-MOVE-STATEMENT/pb8560_move_sign_of_the_sender_2002` (2002),
  `conformance:cases/14.9.24@2014-MOVE-statement/pb8560_move_sign_of_the_sender_2014` (2014), and
  `conformance:cases/14.9.25-MOVE/pb5852_move_sign_of_numeric_value_2023` and
  `conformance:cases/14.9.25-MOVE/pb8560_move_sign_across_activations` (2023).
