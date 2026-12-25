      *>--- conformance-case
      *> id: occurs-key-of-second-phrase-outside-the-table-control
      *> rules: [SR-13.18.38.3-3, 2014-SR-13.18.38.2-3,
      *>     2002-SR-13.16.36.2-3, 1985-SR-VI.5.8.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of occurs-key-of-second-phrase-outside-the-table:
      *> the same program with S subordinate to the table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKSPOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05 T OCCURS 3 ASCENDING KEY IS K DESCENDING KEY IS S.
              10 K PIC X.
              10 S PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
