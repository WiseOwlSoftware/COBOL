      *>--- conformance-case
      *> id: 2014-SR-13_18_62_2-1-control
      *> rules: [SR-13.18.62.3-1, 2014-SR-13.18.62.2-1,
      *>    2002-SR-13.16.60.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_62_2-1:
      *> S is an integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSIDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9 VALUE 1.
       01 S PIC 9(2) VALUE 15.
       01 M PIC X(3) VALIDATE-STATUS
<<            S WHEN ERROR FOR A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
