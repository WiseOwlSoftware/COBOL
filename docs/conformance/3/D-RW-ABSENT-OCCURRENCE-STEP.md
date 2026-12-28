- **D-RW-ABSENT-OCCURRENCE-STEP — the column of a later occurrence when an earlier one is wholly absent (§2023:13.18.38.4 GR12).** §2023:13.18.38.4
  GR12b places a later occurrence "integer-3 columns to the right of the column they occupy in the preceding occurrence",
  and §2023:13.18.41.4 GR2b treats an entry whose PRESENT WHEN condition is false "as though the entry were omitted";
  neither says from which column the step is measured when the preceding occurrence printed nothing. Wise Owl COBOL
  measures it from the column the entry lays out when it is present: with `03 OCCURS 2 TIMES STEP 10` over two operands
  `COLUMN PLUS 2 PLUS 2` after a 5-column item, the second occurrence prints at columns 17 and 19 whether or not the
  first one printed. Measuring from the horizontal counter instead would put every operand of the absent occurrence on
  one column and the present occurrence's operands on top of each other. GnuCOBOL 3.2.0 cannot express the case (it
  implements neither the VARYING clause nor a multiple COLUMN operand), so it gives no precedent. <!-- maintainers: Witnessed by
  `conformance:cases/13.18.64-VARYING/pb6178-absent-field-anchor-layout`. -->
