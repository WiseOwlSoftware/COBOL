      *>--- conformance-case
      *> id: code-set-second-record-binary-85-control
      *> rules: [1985-SR-VII.3.4.3-1]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> The control of code-set-second-record-binary-85: the item of
      *> the second record description entry has usage DISPLAY,
      *> implicitly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607CSC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M607CSC.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AA.
       01  R1 PIC X(4).
       01  R2 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
