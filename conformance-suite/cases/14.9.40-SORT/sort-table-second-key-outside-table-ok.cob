      *>--- conformance-case
      *> id: sort-table-second-key-outside-table-ok
      *> rules: [SR-14.9.40.3-14, 2002-SR-14.8.36.2-14,
      *>    2014-SR-14.9.36.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of sort-table-second-key-outside-table: both keys
      *> are subordinate to TE. By TK and then TX the elements 22, 21
      *> and 19 become 19, 21 and 22.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTK2ND-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TX PIC 9.
       01 OTHER-K PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "222119" TO TBL
           MOVE 5 TO OTHER-K
           SORT TE ASCENDING KEY TK TX
           DISPLAY TBL
           STOP RUN.
