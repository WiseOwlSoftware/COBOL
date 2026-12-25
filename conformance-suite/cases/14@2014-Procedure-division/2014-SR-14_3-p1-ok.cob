      *>--- conformance-case
      *> id: 2014-SR-14_3-p1-ok
      *> rules: [1985-SR-IV.6.4.1.1-p1, 2002-SR-14.2-p1,
      *>    2014-SR-14.3-p1, SR-14.3-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_3-p1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3NOEND-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D3NOEND-C.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "D".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
       END PROGRAM D3NOEND-C.
