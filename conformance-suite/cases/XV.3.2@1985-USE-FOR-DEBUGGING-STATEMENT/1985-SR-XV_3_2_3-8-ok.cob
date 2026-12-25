      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-8-ok
      *> rules: [1985-SR-XV.3.2.3-8]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XV_3_2_3-8:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGAPN-C.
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
<<         USE FOR DEBUGGING ON WS-A.
       D2-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
