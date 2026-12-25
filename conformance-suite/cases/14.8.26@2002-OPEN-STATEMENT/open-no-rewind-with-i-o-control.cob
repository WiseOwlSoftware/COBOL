      *>--- conformance-case
      *> id: open-no-rewind-with-i-o-control
      *> rules: [2002-SR-14.8.26.2-5, 2014-SR-14.9.26.2-5,
      *>    SR-14.9.27.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-32]
      *> source-format: fixed
      *>---
      *> The control of open-no-rewind-with-i-o: the same program
      *> without the NO REWIND phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRIOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opnrio.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
