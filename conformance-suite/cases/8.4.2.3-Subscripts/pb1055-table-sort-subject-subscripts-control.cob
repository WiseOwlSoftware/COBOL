      *>--- conformance-case
      *> id: pb1055-table-sort-subject-subscripts-control
      *> rules: [SR-8.4.2.3.3-6, SR-14.9.40.3-13, 2014-SR-14.9.36.2-13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of pb1055-table-sort-subject-subscripts: data-name-2 is
      *> subscripted as a table is: without a subscript for its own
      *> OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1055NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 ROW OCCURS 2.
             10 E PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           SORT E(1) ASCENDING
           DISPLAY "DONE"
           STOP RUN.
