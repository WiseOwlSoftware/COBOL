      *>--- conformance-case
      *> id: 2014-RV-15_28_2-2
      *> rules: [2014-RV-15.28.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.28.2 RV2 (EXCEPTION-LOCATION-N function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-USER CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       FUNCTION-ID. Fn-Mix.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC N(60).
       LINKAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       PROCEDURE DIVISION USING A RETURNING B.
       Fn-Sec SECTION.
           RAISE EXCEPTION EC-USER-DD.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO N3.
           DISPLAY FUNCTION DISPLAY-OF(N3 (1:16)) "|".
           MOVE A TO B.
       END FUNCTION Fn-Mix.
       IDENTIFICATION DIVISION.
       CLASS-ID. Cls-One INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. Do-It.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N4 PIC N(60).
       PROCEDURE DIVISION.
       Meth-Para.
           RAISE EXCEPTION EC-USER-EE.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO N4.
           DISPLAY FUNCTION DISPLAY-OF(N4 (1:18)) "|".
       END METHOD Do-It.
       END FACTORY.
       END CLASS Cls-One.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Mix-Prog.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Cls-One
           FUNCTION Fn-Mix.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(60).
       01 R PIC 9.
       PROCEDURE DIVISION.
       Main-Sec SECTION.
       my-Para.
           IF FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) = 1
             AND FUNCTION EXCEPTION-LOCATION-N = N" "
               DISPLAY "NONE=ONE SPACE"
           ELSE
               DISPLAY "NONE=BAD"
           END-IF.
           RAISE EXCEPTION EC-USER-BB.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO N1.
           DISPLAY FUNCTION DISPLAY-OF(N1 (1:31)) "|".
           IF N1 (32:1) NOT = N" "
               DISPLAY "LINE ID"
           ELSE
               DISPLAY "NO LINE ID"
           END-IF.
           COMPUTE R = FUNCTION Fn-Mix(1).
           INVOKE Cls-One "Do-It".
           STOP RUN.
       END PROGRAM Mix-Prog.
