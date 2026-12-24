      *>--- conformance-case
      *> id: 2014-RV-15_28_2-1
      *> rules: [2014-RV-15.28.2-1, 2014-FMT-15.28.1]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.28.2 RV1 (EXCEPTION-LOCATION-N function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOLOCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           IF FUNCTION EXCEPTION-LOCATION-N = N" "
               DISPLAY "NATIONAL SPACE"
           ELSE
               DISPLAY "OTHER"
           END-IF
           IF FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) = 1
               DISPLAY "LEN 1"
           ELSE
               DISPLAY "LEN OTHER"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           ADD 5 TO X
           STOP RUN.
