      *>--- conformance-case
      *> id: debugging-85-all-procedures-in-two-statements-ok
      *> rules: [1985-SR-XV.3.2.3-7]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of debugging-85-all-procedures-in-two-statements:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGAP2-C.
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
