      *>--- conformance-case
      *> id: 2014-SR-13_18_45_2-7-ok
      *> rules: [2014-SR-13.18.45.2-7, SR-13.18.45.3-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_45_2-7: T is no table and is
      *> written without a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7D3K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2).
           05  T PIC X(2).
       66  X1 RENAMES A THRU T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
