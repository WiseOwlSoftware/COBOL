      *>--- conformance-case
      *> id: sort-table-subject-in-a-table-without-occurs-control
      *> rules: [SR-14.9.40.3-13, 2014-SR-14.9.36.2-13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of sort-table-subject-in-a-table-without-occurs: the
      *> item subordinate to ENT that is sorted has an OCCURS clause.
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
           SORT L (1) ASCENDING
           DISPLAY "DONE"
           STOP RUN.
