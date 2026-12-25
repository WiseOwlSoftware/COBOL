      *>--- conformance-case
      *> id: pb1173-sort-table-key-inner-occurs-control
      *> rules: [SR-14.9.40.3-14, 2002-SR-14.8.36.2-14,
      *>    2014-SR-14.9.36.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb1173-sort-table-key-inner-occurs: the key data
      *> item has no OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TIN PIC 9 OCCURS 2.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE ASCENDING KEY TK
           DISPLAY "DONE"
           STOP RUN.
