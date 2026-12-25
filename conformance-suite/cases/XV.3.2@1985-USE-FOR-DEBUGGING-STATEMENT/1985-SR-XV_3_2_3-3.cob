      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-3
      *> rules: [1985-SR-XV.3.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XV_3_2_3-3-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR3: statements outside the set of debugging
      *> sections shall not refer to procedure-names defined within it.
      *> P1 performs D1-PARA. The control does not. Fails if the marked
      *> line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGOUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P2.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
<<         PERFORM D1-PARA.
       P2.
           DISPLAY "DONE".
           STOP RUN.
