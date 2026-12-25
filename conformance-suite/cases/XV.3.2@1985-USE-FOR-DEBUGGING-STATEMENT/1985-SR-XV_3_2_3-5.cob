      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-5
      *> rules: [1985-SR-XV.3.2.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XV_3_2_3-5-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR5: procedure-names defined within debugging
      *> sections shall not appear in USE FOR DEBUGGING statements. D2
      *> names D1-PARA. The control names P2. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGPN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P1.
       D1-PARA.
           CONTINUE.
       D2 SECTION.
<<         USE FOR DEBUGGING ON D1-PARA.
       D2-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
