*>--- conformance-case
*> id: pb6329-evaluate-sign-refmod-subject
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1, 2014-SR-14.9.12.2-7]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6329. A partial-expression selection object is treated as the conditional expression that results
      *> from preceding it by the selection subject (ISO 1989:2023 14.9.13.3 SR8; 2002 14.8.12.2 SR8; 2014 14.9.12.2 SR8),
      *> so `EVALUATE NUM(1:2) WHEN POSITIVE` is `NUM(1:2) IS POSITIVE`. The sign condition's operand is an arithmetic
      *> expression (2002 8.8.1; 2014 and 2023 8.8.4.1.6.2 / 8.8.4.7.3 SR1: "any single numeric data item ... or any form
      *> of arithmetic expression"), and an arithmetic expression is built from identifiers referencing a NUMERIC
      *> data item (8.8.1.1). A reference-modified item is class and category alphanumeric (8.4.3.3.4 GR6; 2002 and
      *> 2014 8.4.2.3.3 GR6), so the slice is no sign operand, and the written `IF NUM(1:2) IS POSITIVE` is refused
      *> (COBOL0844). The partial form compiled clean and decoded the two-character slice as a number. The
      *> 1985 text has no partial expression (COBOL0900 there, not this rule).
      *>   cite.py --check "§2023:8.4.3.3.4 GR6" "otherwise they are considered class and category alphanumeric" -> OK
      *>   cite.py --check "§2023:8.8.4.7.3 SR1" "any single numeric data item described with a usage other than a standard floating-point usage" -> OK
      *>   cite.py --check "§2023:14.9.13.3 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
      *>   cite.py --check "§2002:14.8.12.2 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
      *>   cite.py --check "§2014:14.9.12.2 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE NUM(1:2)
              WHEN POSITIVE DISPLAY "P"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
