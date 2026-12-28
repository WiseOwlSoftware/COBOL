- **D-VALIDATE-CAPACITY — identifier-1 of VALIDATE may be the item the CAPACITY phrase of an OCCURS clause names.** Identifier-1 "shall
  reference a data item described in the file, linkage, local-storage, or working-storage section" (`§2023:14.9.50.3 SR1`, `§2014:14.9.46.2 SR1`).
  Data-name-3 of the CAPACITY phrase has no data description entry of its own: it "shall not be defined elsewhere in the source element"
  (`§2023:13.18.38.3 SR30`, `§2014:13.18.38.2 SR30`), and the phrase is its definition: "Data-name-3 defines a numeric data item that contains the current capacity of
  the associated table" (`§2023:13.18.38.4 GR15`, `§2014:13.18.38.3 GR15`). The standard does not say whether an item defined so is one "described in" the section.

  **Wise Owl COBOL reads the definition as a description in the section of the OCCURS entry, and accepts the statement.** The phrase is part of a data description
  entry of that section, and GR15 makes what it defines a numeric data item, which a sending operand may reference as any other. The rule excludes what no
  entry of those sections defines: a LINAGE-COUNTER, PAGE-COUNTER or LINE-COUNTER, a report or screen item (COBOL7360).
  The item is an unsigned integer that always holds the capacity, so it is valid on format and has no other check: a VALIDATE-STATUS clause
  WHEN NO ERROR that names it applies, and the capacity is not changed.

  **The item is subordinate to no group.** SR30 gives it a level under a condition and for a purpose: "If qualifiers are required for uniqueness, it shall be treated as though
  implicitly defined at the same level as the entry containing the OCCURS clause." That says which names qualify it, not that a group contains it: it has no storage in the
  group. A VALIDATE of the group that contains the table therefore does not have the item "referenced directly or indirectly as the operand of the VALIDATE statement", and a data item whose VALIDATE-STATUS clauses name the item alone
  "remains unchanged" (`§2023:13.18.62.4 GR6`, `§2014:13.18.62.3 GR6`).
  <!-- maintainers: Witness: `conformance:wiseowl/cases/14.9.50-VALIDATE/validate_of_a_capacity_item`. -->
