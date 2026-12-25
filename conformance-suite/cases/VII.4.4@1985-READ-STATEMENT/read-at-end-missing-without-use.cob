      *>--- conformance-case
      *> id: read-at-end-missing-without-use
      *> rules: [1985-SR-VII.4.4.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: read-at-end-missing-without-use-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDNOAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdnoae.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
