      *>--- conformance-case
      *> id: pb1173-sort-table-key-subscripted-control
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Control of pb1173-sort-table-key-subscripted: the key data item
      *> is not subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TV PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE ASCENDING KEY TK
           DISPLAY "DONE"
           STOP RUN.
