      *>--- conformance-case
      *> id: debugging-85-subscripted-item-within-table
      *> rules: [1985-SR-XV.3.2.3-10]
      *> flag: {kind: syntax, at: [85]}
      *> control: debugging-85-subscripted-item-within-table-ok
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XV.3.2.3 SR10: if identifier-1 has an OCCURS clause or is
      *> subordinate to one, it shall be written without subscripts.
      *> CELL is subordinate to a table and is subscripted. The control
      *> omits the subscript. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGSUC.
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
<<         USE FOR DEBUGGING ON CELL (1).
       D1-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           CONTINUE.
       P2.
           DISPLAY "DONE".
           STOP RUN.
