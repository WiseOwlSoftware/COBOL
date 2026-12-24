      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_20-legal-2
      *> rules: [2002-RV-15.5-T22.20, 2014-RV-15.6-T22.21]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 20 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLOCD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 0.
       01 L PIC X(60).
       01 WANT PIC X(27) VALUE "EXLOCD; MAIN-PARA OF MAIN; ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           IF FUNCTION EXCEPTION-LOCATION (1:27) = WANT
               DISPLAY "LOCATION OK"
           ELSE
               MOVE FUNCTION EXCEPTION-LOCATION TO L
               DISPLAY "LOCATION BAD [" L "]"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DIVIDE A BY B GIVING C
           DISPLAY "DONE"
           STOP RUN.
