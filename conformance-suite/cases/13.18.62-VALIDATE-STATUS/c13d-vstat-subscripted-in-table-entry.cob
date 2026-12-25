      *>--- conformance-case
      *> id: c13d-vstat-subscripted-in-table-entry
      *> rules: [SR-13.18.62.3-7, 2014-SR-13.18.62.2-7,
      *>     2002-SR-13.16.60.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-vstat-subscripted-in-table-entry-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.62.3 SR7 b): where the clause is in an entry
      *> subject to an OCCURS clause, identifier-2 shall not be
      *> subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D483.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 A PIC 9.
           05 T PIC 9 OCCURS 3.
       01  MS.
           05 M PIC X OCCURS 3
               VALIDATE-STATUS "E" WHEN ERROR FOR
<<                 T (1).
       PROCEDURE DIVISION.
           VALIDATE R
           DISPLAY "OK"
           STOP RUN.
