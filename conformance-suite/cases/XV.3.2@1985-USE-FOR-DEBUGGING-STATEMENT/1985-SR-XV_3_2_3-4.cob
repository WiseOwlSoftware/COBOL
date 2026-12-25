      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-4
      *> rules: [1985-SR-XV.3.2.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XV_3_2_3-4-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR4: except in the USE FOR DEBUGGING statement,
      *> a debugging section may refer to procedure-names of another USE
      *> procedure only with PERFORM. D1 goes to D2-PARA. The control
      *> performs it. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGGOTO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P1.
       D1-PARA.
<<         GO TO D2-PARA.
       D2 SECTION.
           USE FOR DEBUGGING ON P2.
       D2-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
