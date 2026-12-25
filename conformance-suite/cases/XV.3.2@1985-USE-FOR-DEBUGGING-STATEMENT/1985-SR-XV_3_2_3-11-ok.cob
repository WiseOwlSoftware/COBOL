      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-11-ok
      *> rules: [1985-SR-XV.3.2.3-11]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XV_3_2_3-11:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGITM-C.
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
<<         MOVE DEBUG-ITEM TO WS-B.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           MOVE WS-A TO WS-B.
       P2.
           DISPLAY "DONE".
           STOP RUN.
