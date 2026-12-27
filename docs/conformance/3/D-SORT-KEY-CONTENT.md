- **D-SORT-KEY-CONTENT — a SORT or MERGE that compares a key whose content is not valid (§2023:14.9.40.4 GR8, GR19; §2023:14.9.24.4
  GR3; §2023:14.6.13.2 GR2, GR3; §2002:14.5.12.2 GR1; §2014:14.6.12.2 GR2, GR3)**: four readings. **(a) A key data item is a sending
  operand.** No rule of SORT or MERGE says so in those words. §2023:14.6.7 (the same text in 2002 and 2014) defines one: "An operand is a
  sending operand if its contents prior to the execution of a statement may be used by the execution of the statement", and the keys
  "are compared according to the rules for comparison of operands in a relation condition". So with checking on, comparing a numeric
  key that would be false in a numeric class condition sets EC-DATA-INCOMPATIBLE to exist, and comparing a standard floating-point key that
  is a NaN or an infinity sets EC-DATA-NOT-FINITE to exist (COBOL-2014 and COBOL-2023), as an IF of the same two items does. The file
  SORT, the MERGE and the table SORT answer alike. **(b) Only a compared key counts**: "If the content of a sending operand is not
  referenced by a given execution of a statement, any incompatible data in that operand is not detected" (§2023:14.6.13.2). A less
  significant key is compared only between records or elements that are equal in every more significant one, and a SORT of one record compares none;
  the last records of a MERGE, returned when every other file is at its end, are compared with nothing. **(c) The condition is the SORT's or
  the MERGE's**, whichever statement is executing when two records are compared (a RELEASE that fills the memory limit sorts a run,
  D-SWK): the checking is the one in effect for the SORT or MERGE, and the condition is set to exist when the records have been
  sequenced, before the first is returned, so an output procedure does not run and no GIVING file is opened. **(d) An abandoned MERGE leaves
  no USING file open.** §2023:14.9.24.4 GR7 c) performs their as-if CLOSE after the output procedure, which such a MERGE never reaches; they are
  closed when the condition is set to exist, as GR6 orders for EC-SORT-MERGE-SEQUENCE. With checking off the results are the undefined
  ones of §2023:14.6.13.2 GR2: the key orders as the value its content decodes to. A NaN orders below every other value of its
  usage. <!-- maintainers: Witnesses: `conformance:cases/14.6.13.2-Incompatible-data/pb8081_file_sort_invalid_numeric_key`,
  `conformance:cases/14.6.13.2-Incompatible-data/pb8081_sort_key_not_finite`,
  `conformance:wiseowl/cases/14.9.24-MERGE/pb8081_merge_invalid_key_closes_using`, `unit:SortKeyCheckTests`. -->
