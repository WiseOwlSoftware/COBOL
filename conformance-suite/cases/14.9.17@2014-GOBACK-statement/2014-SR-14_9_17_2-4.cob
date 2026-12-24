      *>--- conformance-case
      *> id: 2014-SR-14_9_17_2-4
      *> rules: [2014-SR-14.9.17.2-4]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.17.2 SR4 (GOBACK statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r17 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4SL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA CLASS CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION OBJECT CA.
       H-P.
           DISPLAY "CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           CALL "SR4SLS".
           DISPLAY "AFTER-A".
           INVOKE CB "New" RETURNING O.
           INVOKE O "M1".
           DISPLAY "AFTER-C".
           STOP RUN.
       END PROGRAM SR4SL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4SLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA CLASS CB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE CB.
       PROCEDURE DIVISION RAISING CA.
       S-P.
           INVOKE CB "New" RETURNING X.
           GOBACK RAISING X.
       END PROGRAM SR4SLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS CA.
       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS FROM CA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING CA.
       M-P.
           SET W TO SELF.
           GOBACK RAISING W.
       END METHOD M1.
       END OBJECT.
       END CLASS CB.
