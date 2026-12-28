- **D-ABBREVIATED-PARENTHESES — parentheses around one operand of an abbreviated relation.** A relation condition of a
  consecutive sequence may be abbreviated when "no parentheses are used within such a consecutive sequence"
  (`§2023:8.8.4.12.1 p1`, `§2014:8.8.4.2.4 p1`, `§2002:8.8.4.2.4 p1`, `§1985:VI.6.3.3 p1`, one text). The sentence speaks of
  a sequence of conditions, so the parentheses it excludes are those that group conditions. "An arithmetic expression
  enclosed in parentheses" is itself an arithmetic expression (`§2023:8.8.1.1 p1`), so `(2)` in `A = 1 OR (2)` is one
  operand and groups no conditions. Wise Owl COBOL accepts it at every edition as `A = 1 OR A = 2`, and likewise
  `A = 1 OR (2) OR 3` and `A = 1 OR (1 + 2)`. Parentheses around conditions stay excluded: `A = 1 OR (2 OR 3)` and
  `(A = 1) OR 3` are refused (COBOL2318). <!-- maintainers: Witnesses:
  `conformance:cases/8.8.4.12-Abbreviated-combined-relation-conditions/abbrev-relation-operand-in-parentheses`,
  `conformance:cases/8.8.4.12-Abbreviated-combined-relation-conditions/abbrev-relation-objects-in-parentheses` and
  `conformance:cases/8.8.4.12-Abbreviated-combined-relation-conditions/abbrev-relation-first-in-parentheses`. -->
