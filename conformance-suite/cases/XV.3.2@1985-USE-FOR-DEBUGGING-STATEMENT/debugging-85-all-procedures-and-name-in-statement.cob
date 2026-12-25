      *>--- conformance-case
      *> id: debugging-85-all-procedures-and-name-in-statement
      *> rules: [1985-SR-XV.3.2.3-8]
      *> flag: {kind: syntax, at: [85]}
      *> control: debugging-85-all-procedures-and-name-in-statement-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR8: when ALL PROCEDURES is specified,
      *> procedure-name-1 shall not be specified in any USE FOR
      *> DEBUGGING statement. One statement writes both. The control
      *> omits P2. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGAPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
<<         USE FOR DEBUGGING ON ALL PROCEDURES P2.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
