      *>--- conformance-case
      *> id: sort-table-subject-without-occurs-control
      *> rules: [2002-SR-14.8.36.2-13, 2014-SR-14.9.36.2-13,
      *>    SR-14.9.40.3-13, SR-14.9.40.3-15, 2014-SR-14.9.36.2-15,
      *>    2002-SR-14.8.36.2-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of sort-table-subject-without-occurs: data-name-2 has
      *> an OCCURS clause.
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
           SORT B ASCENDING
           DISPLAY "DONE"
           STOP RUN.
