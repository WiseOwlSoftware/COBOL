      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_39-2
      *> rules: [2002-GR-14.5.12.1.5-T14.39, 2014-GR-14.6.12.1.5-T14.49]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 39 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Table 14 row 39: EC-LOCALE-INCOMPATIBLE is a level-3 name, Fatal.
      *> RAISE (14.8.28.3 GR1) raises it; 14.5.12.1.2 GR2 runs the applicable
      *> declarative and then ends the run unit abnormally, so AFTER is never shown.
       >>TURN EC-LOCALE-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCINC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INCOMPATIBLE.
       D1-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-LOCALE-INCOMPATIBLE
           DISPLAY "AFTER"
           STOP RUN.
