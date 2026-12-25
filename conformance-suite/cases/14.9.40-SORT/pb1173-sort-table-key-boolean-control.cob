      *>--- conformance-case
      *> id: pb1173-sort-table-key-boolean-control
      *> rules: [SR-14.9.40.3-14, 2002-SR-14.8.36.2-14,
      *>    2014-SR-14.9.36.2-14, 2014-SR-8.4.1.2.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb1173-sort-table-key-boolean: the key data item is
      *> not of class boolean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173TB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TB PIC 1 USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE ASCENDING KEY TK
           DISPLAY "DONE"
           STOP RUN.
