      *>--- conformance-case
      *> id: pb846-sort-table-no-key-anywhere-control
      *> rules: [SR-14.9.40.3-15, 2014-SR-14.9.36.2-15,
      *>    2002-SR-14.8.36.2-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb846-sort-table-no-key-anywhere: the description of
      *> the table has a KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB846N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 TE OCCURS 5 ASCENDING KEY IS TK
              INDEXED BY IX.
             10 TK PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SORT TE.
           DISPLAY "DONE"
           STOP RUN.
