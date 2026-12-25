      *>--- conformance-case
      *> id: g2lct02-linage-counter-move-receiving-control
      *> rules: [2002-SR-8.4.2.13.2-2, SR-8.4.3.14.3-2,
      *>    2014-SR-8.4.2.14.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> g2lct02-linage-counter-move-receiving:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LCT02-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "G2LCT02.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 20 LINES.
       01  LREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CONTINUE.
           CLOSE LPF.
           DISPLAY "OK"
           STOP RUN.
