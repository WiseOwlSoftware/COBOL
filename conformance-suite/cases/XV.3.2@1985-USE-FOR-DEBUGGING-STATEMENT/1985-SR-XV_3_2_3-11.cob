      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-11
      *> rules: [1985-SR-XV.3.2.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XV_3_2_3-11-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR11: DEBUG-ITEM may be referenced only from
      *> within a debugging section. P1, a non-declarative paragraph,
      *> references it. The control references it in the debugging
      *> section instead. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGITM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(4) VALUE "ABCD".
       01  WS-B PIC X(4) VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P2.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
<<         MOVE DEBUG-ITEM TO WS-B.
       P2.
           DISPLAY "DONE".
           STOP RUN.
