      *>--- conformance-case
      *> id: sort-table-inside-a-table-not-subscripted
      *> rules: [2002-SR-14.8.36.2-13]
      *> flag: {kind: syntax, at: [2002]}
      *> control: sort-table-subject-rightmost-not-all-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.2 SR13: "If data-name-2 is subject to more than
      *> one level of OCCURS clauses, subscripts shall be specified for
      *> all levels with the exception that the rightmost subscript
      *> shall be the word ALL." The marked SORT statement writes no
      *> subscript for a table inside a table. Fails if it is accepted
      *> in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02STNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 ROW OCCURS 2.
              10 E PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ZERO TO T
<<         SORT E ASCENDING
           DISPLAY "DONE"
           STOP RUN.
