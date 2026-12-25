      *>--- conformance-case
      *> id: debugging-85-debug-name-in-exception-procedure
      *> rules: [1985-SR-XV.3.2.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: debugging-85-debug-name-in-exception-procedure-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR11: DEBUG-ITEM may be referenced only from
      *> within a debugging section. A USE AFTER ERROR procedure
      *> references DEBUG-NAME, a part of it. The control references it
      *> in the debugging section instead. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGNAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGNAM.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-B PIC X(4) VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P2.
       D1-PARA.
           CONTINUE.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       E1-PARA.
<<         MOVE DEBUG-NAME TO WS-B.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
