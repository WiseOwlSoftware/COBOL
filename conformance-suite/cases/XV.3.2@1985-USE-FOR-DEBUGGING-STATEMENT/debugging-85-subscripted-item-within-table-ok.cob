      *>--- conformance-case
      *> id: debugging-85-subscripted-item-within-table-ok
      *> rules: [1985-SR-XV.3.2.3-10]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of debugging-85-subscripted-item-within-table:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGSUC-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 3 TIMES.
           05  ROW-G OCCURS 3 TIMES.
               10  CELL PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
<<         USE FOR DEBUGGING ON CELL.
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
