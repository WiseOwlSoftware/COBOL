- **D-EDIT-SIGN-ZERO — The editing sign of a value the store truncates to zero (§2023:13.18.40.5 GR5, §2023:14.9.25.4 GR6, §2023:14.6.8.2 GR5).** An editing sign control symbol (the fixed `+`, `-`, `CR`, `DB`, the floating `+` and
  `-`, and a PICTURE EDITING character-1 under a FOR phrase) shows the Table 8/Table 9 column for "the value of the data
  item", whose first column is "Positive or zero value", and the data item holds the value AFTER alignment and
  truncation (§2023:14.6.8.2 GR5, for a numeric-edited receiver: "further alignment, zero fill or truncation, and transfer of
  digits take place as described in the general rules and editing rules in 13.18.40"). So `MOVE -0.001 TO PIC -9.99`
  stores zero and prints ` 0.00` (`+0.00` for `PIC +9.99`, `0.00  ` for `PIC 9.99CR`), and `MOVE -100 TO PIC -99`, whose
  high-order digit truncates, prints ` 00` (§2023:8.8.4.2.4 says the same of comparisons: "Zero is considered a unique value
  regardless of the sign"). The sign is decided
  ONCE per edit, from the digit string the receiver holds, and the sign of a format 2 (locale) PICTURE (GR18 `+`) is decided from the same stored value. GnuCOBOL 3.2 agrees for the edited receiver: it shows no `-`, CR or DB when the digits that land in the picture are all zero. <!-- maintainers: `CobolEdit.Render`, `CobolLocaleEdit.Format`; GnuCOBOL `cob_move_display_to_edited`, `neg && !is_zero` --> The editing sign follows the stored value at every edition: the 1985 PICTURE clause's editing sign
  table heads the same first column `DATA ITEM POSITIVE OR ZERO`, and a negative zero's value is zero. A signed NUMERIC receiver is the adjacent case,
  and its sign is the SENDER's at every edition: §1985:VI.6.19.4 GR4b.1 and §2002:14.8.24.3 GR4b.1 place "the sign of the
  sending operand", and §2014:14.9.24.3 GR6d.2.a and §2023:14.9.25.4 GR6d.2.a represent "the sign of the numeric value", the
  value that enters "Alignment of the numeric value by decimal point, any necessary zero filling, any truncation of digits"
  and not its result. So `MOVE -100 TO PIC S9(2)` stores a NEGATIVE zero (`-00`), as GnuCOBOL does. §2014:14.9.24.3 GR6c and
  §2023:14.9.25.4 GR6c add that a receiver "described with the same usage specification as the sending operand" is given "the data in
  the sending operand" "without change". Read of a DISPLAY item moved to a DISPLAY item of another picture, that text cannot mean the
  characters, which GR6d aligns and truncates; read of the sign it says what GR6d.2.a says, so the two give one result.
  **Between two items of one description the content is copied** (GR6c: "without change"; the 1985 and 2002 texts convert only what is
  "necessary", §1985:VI.6.19.4 GR4 and §2002:14.8.24.3 GR4): signed DISPLAY, NATIONAL and PACKED-DECIMAL items of the same usage, digits, scale and sign position. The
  sign arrives in the form the sender holds it: X'000D' arrives as X'000D', and the characters `123` of a `PIC S9(3)` item, whose last digit carries no
  over-punch and is positive, arrive as `123` and not as `12C`. A MOVE to an item of another description converts, and writes the sign in
  the form this compiler gives it.
  **Which receivers can hold it.** A DISPLAY or NATIONAL item (its sign is a character or an over-punch), and a PACKED-DECIMAL item,
  whose sign nibble (C or D, A.1 item 215) has a place apart from its digits. A floating-point item is an ISO/IEC 60559 number, whose zero
  has a sign, so it holds the sender's too. A BINARY item is two's complement (A.1 item 205), which has one zero: a zero moved
  into one is positive, and so is that zero moved on.
  **The literal `-0` is a negative sender** at every edition: operational signs "are associated with signed numeric data items and signed
  numeric literals to indicate their algebraic properties" (§1985:IV.4.3.5, §2002:8.5.1.4, §2014:8.5.1.4, §2023:8.5.1.5), so its minus is the
  sending operand's sign. `MOVE -0`, `INITIALIZE ... REPLACING ... BY -0`, `VALUE -0` and SET condition-name TO TRUE with a `-0` in the
  condition-name's VALUE clause all give `-00`: a VALUE clause's literal is the item's initial content, so the item holds what a MOVE of the
  literal gives it.
  **MAX, MIN and MEDIAN return an argument's content**, its sign included: "The returned value is the content of the argument-1 having the
  greatest value" (§2023:15.59.4 RV1; MIN, §2023:15.63.4 RV1; the leftmost of equal values, RV2), and MEDIAN of an odd number of arguments "the
  content of the argument whose value is the middle value" (§2023:15.61.1). Every other numeric function forms a value, whose zero is positive, MEDIAN
  of an even number (a mean) included.
  **Implementor's choices.** An arithmetic statement stores a value, and no edition gives a zero result a sign: a fixed-point receiver stores
  it positive, whatever the operands' signs. A floating-point receiver stores the zero that ISO/IEC 60559 arithmetic gives, which is
  negative for `COMPUTE F = -5 * 0` with floating-point operands, so a MOVE of that item gives `-00`. An argument passed BY VALUE is stored as
  by a COMPUTE statement (§2023:14.2.3 GR9), so its zero is positive. DISPLAY's conversion is the implementor's (§2023:14.9.11.4 GR1,
  A.1 item 56): the numeric form shows a packed or binary zero as `+00`, whatever its sign, and a DISPLAY item's own sign. <!-- maintainers: Pinned by
  `conformance:wiseowl/cases/14.9.25-MOVE/pb8560_sign_of_zero_choices` (from 85) and
  `conformance:wiseowl/cases/14.9.25-MOVE/pb8560_sign_of_zero_carried` (from 2002).
  Witnesses: `conformance:cases/13.18.40.5-Editing-rules/pb3664_edited_sign_stored_value`, `CobolEditStoredSignTests`,
  `conformance:cases/VI.6.19@1985-MOVE-STATEMENT/pb5852_move_sign_of_sending_operand` (1985),
  `conformance:cases/14.8.24@2002-MOVE-STATEMENT/pb8560_move_sign_of_the_sender_2002` (2002),
  `conformance:cases/14.9.24@2014-MOVE-statement/pb8560_move_sign_of_the_sender_2014` (2014), and
  `conformance:cases/14.9.25-MOVE/pb5852_move_sign_of_numeric_value_2023` and
  `conformance:cases/14.9.25-MOVE/pb8560_move_sign_across_activations` (2023),
  `conformance:cases/14.9.25-MOVE/pb8560_literal_negative_zero` (from 85),
  `conformance:cases/14.9.25-MOVE/pb8560_max_min_content_sign` (from 2002) and
  `conformance:cases/14.9.25-MOVE/pb8560_packed_copied_without_change` (from 2014), and
  `conformance:wiseowl/cases/14.9.25-MOVE/move_of_one_description_copies_the_sign` (from 85). -->
