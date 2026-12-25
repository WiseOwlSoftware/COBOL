      *>--- conformance-case
      *> id: sort-table-subject-without-occurs
      *> rules: [2002-SR-14.8.36.2-13, 2014-SR-14.9.36.2-13,
      *>    SR-14.9.40.3-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort-table-subject-without-occurs-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR13. The data item the marked SORT statement
      *> names has no OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTNOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 A PIC 9.
           05 B PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ZERO TO A B (1) B (2) B (3)
<<         SORT A ASCENDING
           DISPLAY "DONE"
           STOP RUN.
