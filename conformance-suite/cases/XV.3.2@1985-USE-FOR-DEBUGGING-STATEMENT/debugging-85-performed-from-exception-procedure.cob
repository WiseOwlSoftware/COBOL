      *>--- conformance-case
      *> id: debugging-85-performed-from-exception-procedure
      *> rules: [1985-SR-XV.3.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: debugging-85-performed-from-exception-procedure-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR3: statements outside the set of debugging
      *> sections shall not refer to procedure-names defined within it.
      *> The USE AFTER ERROR procedure performs D1-PARA. The control
      *> does not. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGEXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGEXC.TXT".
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
<<         PERFORM D1-PARA.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
