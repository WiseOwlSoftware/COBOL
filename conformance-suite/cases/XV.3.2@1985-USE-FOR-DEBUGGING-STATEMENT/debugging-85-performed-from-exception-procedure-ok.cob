      *>--- conformance-case
      *> id: debugging-85-performed-from-exception-procedure-ok
      *> rules: [1985-SR-XV.3.2.3-3]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of debugging-85-performed-from-exception-procedure:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGEXC-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGEXC-C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P2.
       D1-PARA.
           CONTINUE.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       E1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
