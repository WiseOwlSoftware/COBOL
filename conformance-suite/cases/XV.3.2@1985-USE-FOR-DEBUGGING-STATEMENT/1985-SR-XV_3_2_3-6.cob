      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-6
      *> rules: [1985-SR-XV.3.2.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XV_3_2_3-6-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR6: an identifier, cd-name, file-name or
      *> procedure-name may appear in only one USE FOR DEBUGGING
      *> statement, and only once in it. P1 is written twice in one
      *> statement. The control writes it once. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTWP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
<<         USE FOR DEBUGGING ON P1 P1.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
