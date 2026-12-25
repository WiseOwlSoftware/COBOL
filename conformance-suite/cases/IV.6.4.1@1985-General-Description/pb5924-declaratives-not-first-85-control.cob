      *>--- conformance-case
      *> id: pb5924-declaratives-not-first-85-control
      *> rules: [1985-SR-IV.6.4.1.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-declaratives-not-first-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCLLATE-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5924DCL.DAT"
           ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC  PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "ERR".
       END DECLARATIVES.
       MAIN-S SECTION.
       P1.
           DISPLAY "MAIN".
           STOP RUN.
