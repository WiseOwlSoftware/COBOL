- **D-COMPUTE-BOOLEAN-LENGTH — in a boolean COMPUTE a literal counts toward the length of the value.** "The number of boolean
  positions in the value resulting from the evaluation of boolean-expression-1 is the number of boolean positions in the largest boolean
  item referenced in the expression" (§2023:14.9.8.4 GR3, and §2014:14.9.7.3 GR3 and §2002:14.8.7.3 GR3 in the same words). The rules have
  no definition of "boolean item"; an informative annex calls the data items of category boolean so (§2023:D.10).
  **Determination:** the sentence says of the whole expression what §2023:8.8.2 GR10 (§2014:8.8.2 GR8, §2002:8.8.2 GR8) says of each
  operation, whose length is that "of the larger item referenced in that operation". There an item is any operand, a literal or an
  intermediate value included, and it is here too. So a boolean expression has one length, in COMPUTE as in a relation, an EVALUATE subject
  and an argument, at `--std 2002`, `2014` and `2023`. With Z1 a PIC 1 item of value B"0", `COMPUTE R = Z1 B-OR B"111"` stores B"111", with
  boolean zeros to the right. An ALL literal has no length of its own and takes that of the other operand (§2023:8.3.3.6.4 GR2):
  `Z1 B-OR ALL B"1"` is B"1". ZERO and an ALL literal that no
  operand gives a length, the operand of B-NOT or of a shift, have the length of their own rule (§2023:8.3.3.6.4 GR3, §2014:8.3.1.2.5.3 GR2
  and §2002:8.3.1.2.5.3 GR2): `COMPUTE R = B-NOT ZERO` stores B"1" with boolean zeros to the right. A shift has the length of its first operand (§2023:8.8.2 GR9).
  The other reading, in which data items alone count, does not hold: GR3 takes the value "subject to the specifications in 8.8.2" and no
  rule says which positions of a longer value would be lost; `COMPUTE R = B"111"` is legal and would have no length; and the same term in
  "shall reference only boolean items of length 1" (§2014:8.8.4.1.2.2 SR1) has to include literals, because a boolean condition has a truth
  value only for a result of one position.
  <!-- maintainers: The one place is `BooleanRenderer.Node`; witnessed at the three editions by
  `conformance:cases/14.9.8-COMPUTE/pb8441_compute_boolean_literal_length`, at 2023 for the shifts by
  `conformance:cases/14.9.8-COMPUTE/pb9157_compute_boolean_shift_length`, and for the other uses by
  `conformance:cases/8.8.2-Boolean-expressions/pb8441_boolean_argument_length` and
  `conformance:cases/14.9.13-EVALUATE/pb8444_boolean_subject_length`. -->
