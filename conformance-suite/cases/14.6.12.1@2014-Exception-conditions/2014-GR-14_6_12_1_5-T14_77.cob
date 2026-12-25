      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_77
      *> rules: [2014-GR-14.6.12.1.5-T14.77, GR-14.6.13.1.6-T13.102,
      *>    2002-GR-14.5.12.1.5-T14.66, 2002-GR-14.8.4.3-3,
      *>    GR-8.6.6-p6]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 77 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-RECURSIVE-CALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECURSIVE-FATAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           DISPLAY "START"
           CALL "RECSUB"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM RECURSIVE-FATAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSUB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RECURSIVE-CALL.
       H0P.
           DISPLAY "H=" FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           CALL "RECURSIVE-FATAL"
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM RECSUB.
