      *>--- conformance-case
      *> id: redefines-at-level-01-of-a-sort-record-85-control
      *> rules: [1985-SR-VI.5.10.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of redefines-at-level-01-of-a-sort-record-85: the
      *> second record has no REDEFINES clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006RSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "m1006s.srt".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  R1 PIC X(10).
       01  R2 PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
