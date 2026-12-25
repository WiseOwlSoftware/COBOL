      *>--- conformance-case
      *> id: table-value-on-program-pointer-ok
      *> rules: [SR-13.18.63.3-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of table-value-on-program-pointer: the pointers
      *> have no VALUE clause, and their initial value is null
      *> (§2023:13.18.63.4 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT TYPEDEF STRONG.
           05  P1 USAGE PROGRAM-POINTER OCCURS 2.
       01  G1 TYPE PT.
       PROCEDURE DIVISION.
       MAIN-P.
           IF P1 (1) = NULL AND P1 (2) = NULL DISPLAY "NULL".
           STOP RUN.
