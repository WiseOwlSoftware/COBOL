      *>--- conformance-case
      *> id: 2014-AR-15_70_2-5
      *> rules: [2014-AR-15.70.2-5]
      *> accept: [2014]
      *> requires: [2014-A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.70.2 AR5 (RANDOM function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:15.70.2 AR4, AR5: the current sequence is the run unit's.
      *> A reference without argument-1 in a CALLed program is a
      *> subsequent reference and returns the next number of the
      *> sequence the calling program started.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDRUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE FLOAT-LONG.
       01 B USAGE FLOAT-LONG.
       01 C USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE B = FUNCTION RANDOM(7).
           COMPUTE C = FUNCTION RANDOM.
           COMPUTE B = FUNCTION RANDOM(7).
           CALL "RNDSUB" USING A.
           IF A = C
               DISPLAY "CALLED=NEXT NUMBER"
           ELSE
               DISPLAY "CALLED=OTHER NUMBER"
           END-IF.
           STOP RUN.
       END PROGRAM RNDRUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A USAGE FLOAT-LONG.
       PROCEDURE DIVISION USING A.
       SUB.
           COMPUTE A = FUNCTION RANDOM.
           GOBACK.
       END PROGRAM RNDSUB.
