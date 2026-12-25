      *>--- conformance-case
      *> id: linage-counter-second-receiving-operand-of-move
      *> rules: [2002-SR-8.4.2.13.2-2, 2014-SR-8.4.2.14.2-2,
      *>    SR-8.4.3.14.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: linage-counter-second-receiving-operand-of-move-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.14.3 SR2 (§2002:8.4.2.13.2 SR2, §2014:8.4.2.14.2
      *> SR2): "The LINAGE-COUNTER identifier shall not be referenced
      *> as a receiving operand."
      *> LINAGE-COUNTER is the second of the receiving operands of
      *> MOVE, and the first is an ordinary item. Fails if only the
      *> first receiving operand of MOVE is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCMV2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "LCMV2.TXT".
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
<<         MOVE 1 TO N LINAGE-COUNTER
           IF N = 1
               DISPLAY "N IS 1"
           ELSE
               DISPLAY "N IS NOT 1"
           END-IF
           CLOSE LPF
           STOP RUN.
       END PROGRAM LCMV2.
