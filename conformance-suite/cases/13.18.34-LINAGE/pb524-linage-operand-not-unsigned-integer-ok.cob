      *>--- conformance-case
      *> id: pb524-linage-operand-not-unsigned-integer-ok
      *> rules: [SR-13.18.34.3-2, 2014-SR-13.18.34.2-2,
      *>    2002-SR-13.16.32.2-1, 1985-SR-VII.3.7.3-1]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * The control of pb524-linage-operand-not-unsigned-integer: the same
      * program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2039E6054.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb524n1.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS PG-SIZE LINES.
       01 P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 PG-SIZE PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
