      *>--- conformance-case
      *> id: 2014-GR-7_3_15_3-5
      *> rules: [2014-GR-7.3.15.3-5, 2014-RV-15.85.3-1,
      *>    2014-GR-7.1-T1.12]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.15.3 GR5 (LEAP-SECOND directive). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4L5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       01 T PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86400) TO R.
           DISPLAY "ON 86400 " R.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss" "235960").
           DISPLAY "ON 235960 " T.
           CALL "S4L5B".
           STOP RUN.
       END PROGRAM S4L5.
       >>LEAP-SECOND OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4L5B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       01 T PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86399) TO R.
           DISPLAY "OFF 86399 " R.
           DISPLAY "OFF 86400".
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86400) TO R.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss" "235959").
           DISPLAY "OFF 235959 " T.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss" "235960").
           DISPLAY "OFF 235960 " T.
           GOBACK.
       END PROGRAM S4L5B.
