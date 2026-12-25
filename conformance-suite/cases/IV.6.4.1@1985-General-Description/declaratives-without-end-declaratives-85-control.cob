      *>--- conformance-case
      *> id: declaratives-without-end-declaratives-85-control
      *> rules: [1985-SR-IV.6.4.1.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of declaratives-without-end-declaratives-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCLNOEND-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DCLNOEND-C.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "MAIN".
           STOP RUN.
