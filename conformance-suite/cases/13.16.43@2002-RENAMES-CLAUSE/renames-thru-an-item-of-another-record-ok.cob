      *>--- conformance-case
      *> id: renames-thru-an-item-of-another-record-ok
      *> rules: [SR-13.18.45.3-4, 2014-SR-13.18.45.2-4,
      *>    2002-SR-13.16.43.2-4, 1985-SR-VI.5.11.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of renames-thru-an-item-of-another-record: B1
      *> and B2 are both items of the record B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTHO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  A1 PIC X(2).
       01  B.
           05  B1 PIC X(2).
           05  B2 PIC X(2).
       66  X1 RENAMES B1 THRU B2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
