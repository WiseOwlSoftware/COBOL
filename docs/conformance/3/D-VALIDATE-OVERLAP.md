- **D-VALIDATE-OVERLAP — VALIDATE of an operand that contains the item its DEFAULT or DESTINATION clause names is refused.** The
  operand "shall not contain or overlap" an item that a DESTINATION clause within it names (`§2023:14.9.50.4 GR9`, `§2014:14.9.46.3 GR9`,
  `§2002:14.8.46.3 GR9`), or one that a DEFAULT clause within it names unless the clause follows the description of that item (GR10 of each).
  Both are general rules. Of a general rule that could have been a syntax rule each edition says "An implementation may, but is not
  required to, flag violations of such rules" (`§2023:4.2.2`, `§2014:3.2.1`, `§2002:3.1.1`), so the standard does not ask for a diagnostic.

  **Wise Owl COBOL refuses the statement with COBOL9098, an Error, at every edition with VALIDATE**, wherever the overlap is certain at compile
  time: the operand contains or overlaps the named item in every execution. It is refused whether or not a stage of the
  statement reads the default value, and whether or not the statement is ever executed. A subscript or another reference whose storage is known only at
  run time is accepted, and so is a record that has the clause and is the operand of no VALIDATE. The results of a program that breaks the rule
  are undefined, so a compiler that accepts it conforms too.
  <!-- maintainers: The tests of the refusal are Wise Owl COBOL's own. Pinned by `conformance:wiseowl/cases/14.9.50-VALIDATE/pb9189-validate-default-names-a-later-item`,
  `conformance:wiseowl/cases/14.9.50-VALIDATE/pb5577-validate-default-overlap`, `conformance:wiseowl/cases/14.9.50-VALIDATE/pb5577-validate-destination-overlap`
  and the control `conformance:cases/14.9.50-VALIDATE/pb9189_validate_default_names_an_earlier_item`. -->
