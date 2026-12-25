      *>--- conformance-case
      *> id: 1985-SR-XV_3_2_3-4-ok
      *> rules: [1985-SR-XV.3.2.3-4]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XV_3_2_3-4:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGGOTO-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P1.
       D1-PARA.
           PERFORM D2-PARA.
       D2 SECTION.
           USE FOR DEBUGGING ON P2.
       D2-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
