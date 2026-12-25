      *>--- conformance-case
      *> id: c13d-occurs-depending-subscripted
      *> rules: [SR-13.18.38.3-2, 2014-SR-13.18.38.2-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-depending-subscripted-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR2: data-name-1 shall not be subscripted.
      *> N, an element of a table, is written with a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D427.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 N PIC 9 OCCURS 2 VALUE 2.
       01  M PIC 9 VALUE 2.
       01  R.
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON N (1).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
