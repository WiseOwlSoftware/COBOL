      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-15
      *> rules: [2014-GR-14.9.35.3-15]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR15 (SET statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NEXTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO K
           MOVE K TO R
           GOBACK.
       END FUNCTION NEXTN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR15ST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION NEXTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO NEXTN.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           MOVE NEXTN TO R
           MOVE R TO R-E
           DISPLAY "R=" R-E
           SET FP TO ADDRESS OF FUNCTION NEXTN
           MOVE NEXTN TO R
           MOVE R TO R-E
           DISPLAY "R=" R-E
           STOP RUN.
       END PROGRAM GR15ST.
