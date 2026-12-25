      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_13
      *> rules: [2014-GR-14.6.12.1.5-T14.13, 2014-GR-8.5.1.6.3.6-2,
      *>    2014-GR-14.9.35.3-30, GR-8.5.1.9.6-2, GR-14.9.39.4-30,
      *>    GR-14.6.13.1.6-T13.14]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 13 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *>
      *> The condition exists for "a value higher than the maximum
      *> capacity of the table based on the resources available at
      *> runtime". No computer holds 10 ** 31 occurrences, so the SET
      *> raises it in every implementation: the capacity stays 1, the
      *> USE procedure runs, and the condition, a fatal one, ends the
      *> run unit before the last DISPLAY.
       >>TURN EC-BOUND-TABLE-LIMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TBLLIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D.
          05 E PIC 9 OCCURS DYNAMIC CAPACITY IN CAP FROM 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-TABLE-LIMIT.
       H-P.
           IF CAP = 1 DISPLAY "DECL CAP-UNCHANGED"
           ELSE DISPLAY "DECL CAP-CHANGED" END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       M.
           DISPLAY "START".
           SET CAP TO 9999999999999999999999999999999.
           DISPLAY "AFTER".
           STOP RUN.
