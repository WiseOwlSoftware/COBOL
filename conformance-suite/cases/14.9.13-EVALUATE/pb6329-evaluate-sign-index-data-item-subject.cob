*>--- conformance-case
*> id: pb6329-evaluate-sign-index-data-item-subject
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1, 2014-SR-14.9.12.2-7]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6329, the sibling of pb6329-evaluate-sign-refmod-subject. `EVALUATE IDX WHEN POSITIVE` is
      *> `IDX IS POSITIVE` (14.9.13.3 SR8), whose operand is an arithmetic expression (8.8.4.7.3 SR1). An index data
      *> item (USAGE INDEX) is of class index (8.5.2.1 Table 2), and 13.18.60.3 SR10 lists the contexts it may be
      *> referenced in - a SEARCH or SET statement, a relation condition, an intrinsic function argument - with no
      *> arithmetic expression among them, so the written sign condition is refused (COBOL0844) and the partial form,
      *> which tested the item's storage category (numeric), compiled clean.
      *>   cite.py --check "§2023:8.8.4.7.3 SR1" "any single numeric data item described with a usage other than a standard floating-point usage" -> OK
      *>   cite.py --check "§2023:14.9.13.3 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IDX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE IDX
              WHEN POSITIVE DISPLAY "P"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
