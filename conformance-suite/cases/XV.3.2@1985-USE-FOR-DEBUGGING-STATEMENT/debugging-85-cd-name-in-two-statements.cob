      *>--- conformance-case
      *> id: debugging-85-cd-name-in-two-statements
      *> rules: [1985-SR-XV.3.2.3-6]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the two USE FOR DEBUGGING statements, which
      *>    name one cd-name"}
      *> control: debugging-85-cd-name-in-two-statements-ok
      *> requires: [communication-facility-removed-2014, use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR6: an identifier, cd-name, file-name or
      *> procedure-name may appear in only one USE FOR DEBUGGING
      *> statement, and only once in it. The cd-name CM-IN is named by
      *> two statements. The control names P2 in the second. Fails if
      *> the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTWC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CM-IN FOR INPUT.
       01  CM-REC PIC X(87).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
<<         USE FOR DEBUGGING ON CM-IN.
       D1-PARA.
           CONTINUE.
       D2 SECTION.
<<         USE FOR DEBUGGING ON CM-IN.
       D2-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
