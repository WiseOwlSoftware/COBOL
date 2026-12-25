      *>--- conformance-case
      *> id: sort-table-second-key-outside-the-table-control
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14,
      *>    2002-SR-14.8.36.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of sort-table-second-key-outside-the-table: both keys
      *> are subordinate to the table. The elements 21, 12 and 11 come
      *> out as 11, 12, 21: TK first, then TV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRT2KEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE OCCURS 3.
             10 TK PIC 9.
             10 TV PIC 9.
       01 OTHER-K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "211211" TO TBL
           SORT TE ASCENDING KEY TK TV
           DISPLAY TBL
           STOP RUN.
