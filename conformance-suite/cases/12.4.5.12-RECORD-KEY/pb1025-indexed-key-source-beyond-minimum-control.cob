      *>--- conformance-case
      *> id: pb1025-indexed-key-source-beyond-minimum-control
      *> rules: [SR-12.4.5.12.3-4, 2014-SR-12.4.4.11.2-4,
      *>    2002-SR-12.3.4.12.2-4]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> The control of pb1025-indexed-key-source-beyond-minimum:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025NEGBK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1025NEGBK.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS FH.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 10 TO 50 CHARACTERS.
       01 FR.
          05 FH PIC X(10).
          05 FK PIC X(2).
          05 FT PIC X(38).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
