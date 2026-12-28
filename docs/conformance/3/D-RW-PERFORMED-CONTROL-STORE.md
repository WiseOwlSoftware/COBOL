- **D-RW-PERFORMED-CONTROL-STORE — a store into a control data item that a PERFORM of a USE BEFORE REPORTING procedure
  reaches is compiled and warned of, COBOL9760.** The standard forbids the procedure to alter the item:
  "A USE BEFORE REPORTING procedure shall not alter the value of any control data item" (`§2023:14.9.49.3 SR11`;
  `§1985:XIII.4.9.3 SR4` with "must"; the same rule of `§2002:14.8.45.2 SR11` and `§2014:14.9.45.2 SR11`). The sentence
  speaks of the effect of the procedure, not of the statements in its paragraphs, and a PERFORM brings statements into
  what the procedure executes: "The range of a PERFORM statement consists logically of all those statements that are
  executed as a result of executing the PERFORM statement through execution of the implicit transfer of control to the
  end of the PERFORM statement" (`§1985:VI.6.21.4 GR11`). Against that, the preceding rule of the same statement names
  the range of a PERFORM for GENERATE, INITIATE and TERMINATE and this one does not. The text does not settle whether a
  performed statement counts, so Wise Owl COBOL claims neither reading: the program compiles, with a warning that says so and that
  the next GENERATE statement tests the changed value for a control break. Another compiler may refuse it. A store written in a paragraph of the procedure's own section is refused (COBOL2378). <!-- maintainers: Pinned by
  `unit:DeclarativesStructuralRulesTests`; no conformance-suite test expects the program to be accepted or refused. -->
