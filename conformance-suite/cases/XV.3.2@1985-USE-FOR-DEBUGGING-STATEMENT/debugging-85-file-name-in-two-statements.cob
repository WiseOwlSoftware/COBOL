      *>--- conformance-case
      *> id: debugging-85-file-name-in-two-statements
      *> rules: [1985-SR-XV.3.2.3-6]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the two USE FOR DEBUGGING statements, which
      *>    name one file-name"}
      *> control: debugging-85-file-name-in-two-statements-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR6: an identifier, cd-name, file-name or
      *> procedure-name may appear in only one USE FOR DEBUGGING
      *> statement, and only once in it. The file-name F1 is named by
      *> two statements. The control names P2 in the second. Fails if
      *> the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTWF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGTWF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
<<         USE FOR DEBUGGING ON F1.
       D1-PARA.
           CONTINUE.
       D2 SECTION.
<<         USE FOR DEBUGGING ON F1.
       D2-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
