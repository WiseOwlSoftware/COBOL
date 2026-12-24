      *>--- conformance-case
      *> id: 2014-GR-9_3_6-L3_1
      *> rules: [2014-GR-9.3.6-L3.1]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.6 GRL3.1 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r8 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S16AR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S16ARC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 X PIC X VALUE "X".
       01 Y PIC X VALUE "Y".
       01 Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "NO-MATCH".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE S16ARC "NEW" RETURNING U.
           INVOKE U "R".
           DISPLAY "1".
           INVOKE U "O" USING X.
           DISPLAY "2".
           INVOKE U "O" USING X Y Z.
           DISPLAY "3".
           STOP RUN.
       END PROGRAM S16AR.
       IDENTIFICATION DIVISION.
       CLASS-ID. S16ARC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV PIC X.
       PROCEDURE DIVISION RETURNING RV.
           DISPLAY "R RAN".
       END METHOD R.
       METHOD-ID. O.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       01 B PIC X.
       01 C PIC X.
       PROCEDURE DIVISION USING A OPTIONAL B C.
           DISPLAY "O RAN " A.
       END METHOD O.
       END OBJECT.
       END CLASS S16ARC.
