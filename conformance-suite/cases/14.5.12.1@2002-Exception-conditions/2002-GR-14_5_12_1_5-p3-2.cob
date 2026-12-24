      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-p3-2
      *> rules: [2002-GR-14.5.12.1.5-p3, 2014-GR-14.6.12.1.5-p3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 p3 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2002 14.5.12.1.5 p3: category of a level-2 condition is that of the
      *> level-3 raised. EC-SIZE-TRUNCATION is Fatal, so after the EC-SIZE
      *> declarative completes normally the run unit ends (14.5.12.1.2 GR2).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATFATAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           DISPLAY "START"
           ADD 1 TO N
           DISPLAY "NOT REACHED"
           STOP RUN.
