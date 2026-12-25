      *>--- conformance-case
      *> id: open-extend-with-linage
      *> rules: [2002-SR-14.8.26.2-2, 2014-SR-14.9.26.2-2,
      *>    SR-14.9.27.3-2, 1985-SR-VII.4.3.3-3]
      *> requires: [A.3-34, A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: open-extend-with-linage-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPLIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "oplin.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F LINAGE IS 10 LINES.
       01  R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         OPEN EXTEND F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
