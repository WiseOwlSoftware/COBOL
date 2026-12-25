      *>--- conformance-case
      *> id: linage-counter-second-receiving-operand-of-move-control
      *> rules: [2002-SR-8.4.2.13.2-2, 2014-SR-8.4.2.14.2-2,
      *>    SR-8.4.3.14.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> linage-counter-second-receiving-operand-of-move: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMV2-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "LCMV2-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 20 LINES.
       01  LREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF
           MOVE 1 TO N M
           IF N = 1
               DISPLAY "N IS 1"
           ELSE
               DISPLAY "N IS NOT 1"
           END-IF
           CLOSE LPF
           STOP RUN.
       END PROGRAM LCMV2-C.
