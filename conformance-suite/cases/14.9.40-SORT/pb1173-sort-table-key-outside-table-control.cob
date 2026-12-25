      *>--- conformance-case
      *> id: pb1173-sort-table-key-outside-table-control
      *> rules: [SR-14.9.40.3-14, 2002-SR-14.8.36.2-14,
      *>    2014-SR-14.9.36.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb1173-sort-table-key-outside-table: the key data
      *> item is subordinate to data-name-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
       01 OTHER-K PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE ASCENDING KEY TK
           DISPLAY "DONE"
           STOP RUN.
