      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_15-2
      *> rules: [2002-GR-14.5.12.1.5-T14.15, 2014-GR-14.6.12.1.5-T14.20,
      *>    GR-14.6.13.1.6-T13.24]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 15 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P15F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ECH SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       ECH-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET ADDRESS OF B TO NULL
           MOVE B TO W
           DISPLAY "NOT REACHED"
           STOP RUN.
