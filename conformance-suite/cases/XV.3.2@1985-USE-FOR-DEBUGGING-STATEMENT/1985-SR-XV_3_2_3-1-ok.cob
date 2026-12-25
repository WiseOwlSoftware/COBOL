      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-1-ok
      *> rules: [1985-SR-XV.3.2.3-1]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XV_3_2_3-1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5081S1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N5081S1-C".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
<<     S2 SECTION.
<<         USE FOR DEBUGGING ON MAIN-PARA.
       S2-P.
           EXIT.
       S1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       S1-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           STOP RUN.
