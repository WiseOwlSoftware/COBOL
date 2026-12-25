      *>--- conformance-case
      *> id: debugging-85-identifier-twice-in-statement
      *> rules: [1985-SR-XV.3.2.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: debugging-85-identifier-twice-in-statement-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR6: an identifier, cd-name, file-name or
      *> procedure-name may appear in only one USE FOR DEBUGGING
      *> statement, and only once in it. WS-A is written twice in one
      *> statement. The control writes it once. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTWS.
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
<<         USE FOR DEBUGGING ON WS-A WS-A.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
