- **D-ALR2 — the length of an ANY LENGTH RETURNING item whose receiving item is a group with a variable number of occurrences** (ISO §2023:13.18.2.4 GR1, §2014:13.18.2.3 GR1,
  §2002:13.16.2.3 GR1; §2023:14.8.3.2, §2014:14.8.2.1, §2002:14.7.2.1). **Wise Owl COBOL gives the item the maximum length of the group, whatever the DEPENDING ON item holds,
  zero included.** Two texts pull apart where the number of occurrences is zero. GR1 a) makes the item "a zero-length item when the corresponding argument or returning item of the
  activating runtime element is a zero-length item", and the group is then one (§2023:8.5.4). The conformance of a returning item to an alphanumeric group asks that "the receiving
  operand shall be of the same length as the sending operand", and "For an operand that is described as a variable-occurrence data item, the maximum length is used". The sending
  operand is the ANY LENGTH item, so only the maximum length conforms. The relaxation for an ANY LENGTH sending operand (§2002:14.7.2.2 rule 5) is a rule of elementary items, and the
  group is none. A group passed by reference is measured in the same way (§2023:14.8.2.2: "the maximum length is used"). **Rejected reading:** the current length of the group, which leaves a pair that does not conform. A receiving item that is itself described with ANY LENGTH has the length
  it has in its own activation, zero included. <!-- maintainers: Witnesses: `conformance:cases/13.18.2-ANY-LENGTH/any-length-returning-variable-occurrence-group`,
  `conformance:cases/8.5.4-Zero-length-items/any_length_returning_item_of_a_method`. -->
