      *>--- conformance-case
      *> id: 2014-SR-13_18_45_2-7
      *> rules: [2014-SR-13.18.45.2-7, SR-13.18.45.3-7]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_45_2-7-ok
      *> source-format: fixed
      *>---
      *> §2014:13.18.45.2 SR7 (§2023:13.18.45.3 SR7): "Data-name-2
      *> and data-name-3 shall not be subscripted." Data-name-3 is
      *> written T (2). A subscript can only name an element of a
      *> table, so the OCCURS rule of the same clause is broken with
      *> it.
      *> Fails if the compiler looks at data-name-2 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7D3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2).
           05  T PIC X(2) OCCURS 3.
<<     66  X1 RENAMES A THRU T (2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
