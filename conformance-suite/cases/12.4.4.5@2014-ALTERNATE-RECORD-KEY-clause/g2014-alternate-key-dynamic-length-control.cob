      *>--- conformance-case
      *> id: g2014-alternate-key-dynamic-length-control
      *> rules: [2014-SR-12.4.4.5.2-3, SR-12.4.5.6.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-40, A.4.5]
      *> source-format: fixed
      *>---
      *> The control of g2014-alternate-key-dynamic-length:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3DBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3DBK.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS B
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
          05 D PIC X DYNAMIC LENGTH LIMIT 4.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
