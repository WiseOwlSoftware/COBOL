      *>--- conformance-case
      *> id: open-no-rewind-with-extend-control
      *> rules: [2002-SR-14.8.26.2-5, 2014-SR-14.9.26.2-5,
      *>    SR-14.9.27.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> The control of
      *> open-no-rewind-with-extend:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRX-C.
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
           OPEN EXTEND F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
