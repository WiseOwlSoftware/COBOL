- **D-VALIDATE-CAPACITY — identifier-1 of VALIDATE may be the item the CAPACITY phrase of an OCCURS clause names.** Identifier-1 "shall
  reference a data item described in the file, linkage, local-storage, or working-storage section" (`§2023:14.9.50.3 SR1`, `§2014:14.9.46.2 SR1`).
  data-name-3 of the CAPACITY phrase has no data description entry of its own: it "shall not be defined elsewhere in the source element", and is
  treated "as though implicitly defined at the same level as the entry containing the OCCURS clause" (`§2023:13.18.38.3 SR30`,
  `§2014:13.18.38.2 SR30`). The standard does not say whether an implicitly defined item is one "described in" the section.

  **WiseOwl COBOL reads the implicit definition as a description in the section of the OCCURS entry, and accepts the statement.** The words
  "at the same level as the entry" give the item a place among the entries of that section, and SR30 defines it so that it can be referenced as any
  other data item is. The rule excludes what has no place there: a LINAGE-COUNTER, PAGE-COUNTER or LINE-COUNTER, a report or screen item (COBOL7360).
  The item is an unsigned integer that always holds the capacity, so it is valid on format and has no other check: a VALIDATE-STATUS clause
  WHEN NO ERROR that names it applies, and the capacity is not changed. A VALIDATE of a group that contains
  the table does not process the item, because the item has no storage in the group. SR30 places it in the group all the same, so it is a subordinate item that is not
  processed: a VALIDATE-STATUS clause that names it takes no effect and its subject is initialized (`§2023:13.18.62.4 GR7`, `§2014:13.18.62.3 GR7`).
  <!-- maintainers: Pinned by `conformance:wiseowl/cases/14.9.50-VALIDATE/validate_of_a_capacity_item`. -->
