      *>--- conformance-case
      *> id: index-name-of-another-table-of-the-record-control
      *> rules: [SR-8.4.2.3.3-4, 2014-SR-8.4.1.2.2-4,
      *>    2002-SR-8.4.1.2.2-4, 1985-SR-IV.4.3.8.2.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of index-name-of-another-table-of-the-record: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXOTHTBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 TA PIC X OCCURS 3 TIMES INDEXED BY IA.
          05 TB PIC X OCCURS 3 TIMES INDEXED BY IB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abcdef" TO R.
           SET IA TO 2.
           SET IB TO 2.
           MOVE "X" TO TA (IA).
           DISPLAY R.
           STOP RUN.
