      *>--- conformance-case
      *> id: c13d-vstat-table-occurrences-differ
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>     2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-table-occurrences-differ-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7 b): the numbers of occurrences in the
      *> corresponding OCCURS clauses of identifier-2 and of the
      *> subject shall be equal. The subject occurs 2 times and T 3
      *> times.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D484.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
           05 T PIC 9 OCCURS 3.
           05 U PIC 9 OCCURS 2.
       01  MS.
           05 M PIC X OCCURS 2
               VALIDATE-STATUS "E" WHEN ERROR FOR
<<                 T.
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
