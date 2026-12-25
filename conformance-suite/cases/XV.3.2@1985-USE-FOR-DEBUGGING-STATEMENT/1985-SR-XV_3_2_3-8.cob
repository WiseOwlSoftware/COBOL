      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-8
      *> rules: [1985-SR-XV.3.2.3-8]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the statement with ALL PROCEDURES and the
      *>    statement with a procedure-name"}
      *> control: 1985-SR-XV_3_2_3-8-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR8: when ALL PROCEDURES is specified,
      *> procedure-name-1 shall not be specified in any USE FOR
      *> DEBUGGING statement. D2 names P2. The control names WS-A. Fails
      *> if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGAPN.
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
<<         USE FOR DEBUGGING ON ALL PROCEDURES.
       D1-PARA.
           CONTINUE.
       D2 SECTION.
<<         USE FOR DEBUGGING ON P2.
       D2-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
