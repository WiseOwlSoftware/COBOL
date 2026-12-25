      *>--- conformance-case
      *> id: debugging-sections-apart-85
      *> rules: [1985-SR-XV.3.2.3-1]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the second debugging section and the section
      *>    that stands before it"}
      *> control: debugging-sections-apart-85-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR1: debugging sections shall appear together
      *> immediately after the DECLARATIVES header. The two debugging
      *> sections D1 and D2 have S1 between them. The control writes
      *> them together. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGAPART.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DBGAPART.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       D1-P.
           EXIT.
       S1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       S1-P.
           EXIT.
<<     D2 SECTION.
<<         USE FOR DEBUGGING ON LAST-PARA.
       D2-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           CONTINUE.
       LAST-PARA.
           STOP RUN.
