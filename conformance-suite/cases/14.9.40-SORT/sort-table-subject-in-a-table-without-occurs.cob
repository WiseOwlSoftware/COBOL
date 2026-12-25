      *>--- conformance-case
      *> id: sort-table-subject-in-a-table-without-occurs
      *> rules: [SR-14.9.40.3-13, 2014-SR-14.9.36.2-13]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: sort-table-subject-in-a-table-without-occurs-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR13 (§2014:14.9.36.2 SR13): "Data-name-2 shall
      *> have an OCCURS clause in its data description entry." K is
      *> subordinate to the table ENT, and its reference has the
      *> subscript of that table, but its own entry has no OCCURS clause.
      *> Fails if the compiler asks only whether the item lies in a
      *> table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSUBO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 ENT OCCURS 3.
              10 K PIC 9.
              10 L PIC 9 OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "7" TO T
<<         SORT K (1) ASCENDING
           DISPLAY "DONE"
           STOP RUN.
