      *>--- conformance-case
      *> id: r85-file-description-without-period-control
      *> rules: [1985-SR-VII.3.1.1-p1, 1985-FMT-VII.3.2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-file-description-without-period: the entry
      *> has its period.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16FNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16FNC.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 5 CHARACTERS.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
