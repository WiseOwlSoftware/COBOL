      *>--- conformance-case
      *> id: read-indexed-without-invalid-key-or-use
      *> rules: [1985-SR-IX.4.5.3-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: read-indexed-without-invalid-key-or-use-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNOII.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdnoii.dat"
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
           OPEN INPUT F.
           MOVE "0001" TO K.
<<         READ F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
