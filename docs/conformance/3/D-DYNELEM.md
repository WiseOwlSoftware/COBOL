- **D-DYNELEM — a dynamic-capacity table of elementary items does not match a table of group items.** Two corresponding
  tables of variable-length groups "match when the byte length of their elements is equal and their elements are
  compatible" (§2023:8.5.1.12.3; §2014:8.5.1.9.2). "Compatible" is defined for two groups (§2023:8.5.1.12.1; §2014:8.5.1.9:
  "Two fixed-length groups are always compatible, unless they are strongly typed and have different type definitions"), and the
  text defines nothing for an element that is an elementary item. Wise Owl reads two elementary elements by their byte length
  alone, because an elementary item has no structure to compare, and refuses a table of elementary items against a table
  of group items of the same length: a variable-length group may be moved or compared only when "the other operand is a
  compatible group", and no rule makes the pair compatible. MOVE is refused with COBOL1931 and the relation condition with
  COBOL2492, and the message names the two tables. A group element around the elementary item makes the pair legal. <!-- maintainers: Code:
  `GroupCompatibility.Elements`. Witnesses:
  `conformance:wiseowl/cases/8.5.1.12-Variable-length-groups/pb8043-move-elementary-elements-to-group-elements`,
  `conformance:wiseowl/cases/8.5.1.12-Variable-length-groups/pb8043-compare-elementary-elements-with-group-elements`. -->
