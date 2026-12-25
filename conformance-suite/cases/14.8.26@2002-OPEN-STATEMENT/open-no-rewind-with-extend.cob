      *>--- conformance-case
      *> id: open-no-rewind-with-extend
      *> rules: [2002-SR-14.8.26.2-5, 2014-SR-14.9.26.2-5,
      *>    SR-14.9.27.3-6]
      *> requires: [A.3-33, A.3-34]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: open-no-rewind-with-extend-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opnrx.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
<<         OPEN EXTEND F WITH NO REWIND.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
