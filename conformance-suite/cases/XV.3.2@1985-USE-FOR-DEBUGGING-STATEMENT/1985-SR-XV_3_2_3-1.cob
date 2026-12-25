      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-1
      *> rules: [1985-SR-XV.3.2.3-1]
      *> flag: {kind: syntax, at: [85],
      *>    conflict: "the debugging section and the declarative
      *>    section that precedes it"}
      *> control: 1985-SR-XV_3_2_3-1-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR1: debugging sections shall appear together
      *> immediately after the DECLARATIVES header. S2 is a debugging
      *> section and follows S1. The control writes S2 first. Fails if
      *> the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5081S1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N5081S1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       S1-P.
           EXIT.
<<     S2 SECTION.
<<         USE FOR DEBUGGING ON MAIN-PARA.
       S2-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           STOP RUN.
