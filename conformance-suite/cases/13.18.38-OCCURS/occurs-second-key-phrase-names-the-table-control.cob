      *>--- conformance-case
      *> id: occurs-second-key-phrase-names-the-table-control
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>    2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of occurs-second-key-phrase-names-the-table: the
      *> second KEY phrase names J, an item subordinate to T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKEY2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
           05 T OCCURS 3 ASCENDING KEY IS K DESCENDING KEY IS J.
               10  K PIC X.
               10  J PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
