      *>--- conformance-case
      *> id: open-extend-indexed-random
      *> rules: [2002-SR-14.8.26.2-2, 2014-SR-14.9.26.2-2,
      *>    SR-14.9.27.3-2, 1985-SR-IX.4.4.3-1]
      *> requires: [A.3-34]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: open-extend-indexed-random-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPXIR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opxir.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
<<         OPEN EXTEND F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
