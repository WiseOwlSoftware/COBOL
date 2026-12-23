      *>--- conformance-case
      *> id: 2014-GR-14_6_3-p9
      *> rules: [2014-GR-14.6.3-p9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.3 p9 (Execution). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DEF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION DEF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DEF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
           DISPLAY "1"
           MOVE FUNCTION DEF TO W
           DISPLAY "2"
           STOP RUN.
       END PROGRAM DEMAIN.
