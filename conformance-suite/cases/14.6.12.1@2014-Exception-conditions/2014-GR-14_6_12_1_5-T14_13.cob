      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_13
      *> rules: [2014-GR-14.6.12.1.5-T14.13, 2014-GR-8.5.1.6.3.6-2,
      *>    2014-GR-14.9.35.3-30]
      *> accept: [2014]
      *> requires: [2014-A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 13 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014
      *> repair-r2 by scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           SET CAP TO 3000000000.
           DISPLAY "AFTER".
           STOP RUN.
