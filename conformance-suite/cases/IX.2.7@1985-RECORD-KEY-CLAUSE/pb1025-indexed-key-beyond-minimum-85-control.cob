      *>--- conformance-case
      *> id: pb1025-indexed-key-beyond-minimum-85-control
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb1025-indexed-key-beyond-minimum:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025NEGK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1025negK.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 12 TO 50 CHARACTERS.
       01 FR.
          05 FH PIC X(10).
          05 FK PIC X(2).
          05 FT PIC X(38).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
