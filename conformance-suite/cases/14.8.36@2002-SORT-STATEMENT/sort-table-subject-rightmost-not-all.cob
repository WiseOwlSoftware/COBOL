      *>--- conformance-case
      *> id: sort-table-subject-rightmost-not-all
      *> rules: [2002-SR-14.8.36.2-13]
      *> flag: {kind: syntax, at: [2002]}
      *> control: sort-table-subject-rightmost-not-all-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.2 SR13. The marked SORT statement writes a number
      *> where the rightmost subscript shall be the word ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 ROW OCCURS 2.
              10 E PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ZERO TO T
<<         SORT E (1, 2) ASCENDING
           DISPLAY "DONE"
           STOP RUN.
