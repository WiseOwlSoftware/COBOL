      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-13-control
      *> rules: [2014-SR-12.3.7.2-13, SR-12.3.8.3-13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_7_2-13:
      *> the item has a name that is no function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021A13K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FORMATTED-CURRENT-DATE-1 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
