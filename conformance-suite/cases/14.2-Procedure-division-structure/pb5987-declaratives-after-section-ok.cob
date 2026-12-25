      *>--- conformance-case
      *> id: pb5987-declaratives-after-section-ok
      *> rules: [FMT-14.2.1, 1985-SR-IV.6.4.1.1-p1, 2002-SR-14.2-p1,
      *>    2014-SR-14.3-p1, SR-14.3-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb5987-declaratives-after-section:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5987AS-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5987AS-C.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           DISPLAY "IN-DECLARATIVES".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "B".
           STOP RUN.
