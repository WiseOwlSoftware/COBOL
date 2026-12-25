      *>--- conformance-case
      *> id: debugging-85-refers-to-nondeclarative
      *> rules: [1985-SR-XV.3.2.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: debugging-85-refers-to-nondeclarative-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR2: except in the USE FOR DEBUGGING statement
      *> itself, a debugging section shall not refer to a
      *> non-declarative procedure. D1 performs P2. The control does
      *> not. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGNDR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P1.
       D1-PARA.
<<         PERFORM P2.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
