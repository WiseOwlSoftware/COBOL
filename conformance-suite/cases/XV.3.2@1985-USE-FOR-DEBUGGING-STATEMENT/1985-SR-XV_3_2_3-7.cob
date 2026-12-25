      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-7
      *> rules: [1985-SR-XV.3.2.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XV_3_2_3-7-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR7: the ALL PROCEDURES phrase may appear only
      *> once in a program. It is written twice in one statement. The
      *> control writes it once. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGAPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
<<         USE FOR DEBUGGING ON ALL PROCEDURES ALL PROCEDURES.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
