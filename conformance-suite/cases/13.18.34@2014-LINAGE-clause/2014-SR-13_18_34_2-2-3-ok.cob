      *>--- conformance-case
      *> id: 2014-SR-13_18_34_2-2-3-ok
      *> rules: [SR-13.18.34.3-2, 2014-SR-13.18.34.2-2,
      *>    2002-SR-13.16.32.2-1, 1985-SR-VII.3.7.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_34_2-2-3: the same program without
      *> the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2BF5620DF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "lin.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 9 LINES
           LINES AT BOTTOM W.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P0.
           OPEN OUTPUT LPF
           CLOSE LPF
           STOP RUN.
