      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_1-2
      *> rules: [2014-GR-14.6.12.1.1-2]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.1 GR2 (Exception conditions). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.6.12.1.1-2: a runtime element a declarative
      *> activates directly ends the run unit
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       >>TURN EC-USER-HALT CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. DNNC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D1.
           DISPLAY "IN-DECL METHOD"
           EXIT METHOD.
       END DECLARATIVES.
       M SECTION.
       M1P.
           DIVIDE Z INTO N
           DISPLAY "NOT-REACHED".
       END METHOD M1.
       END FACTORY.
       END CLASS DNNC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DNNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D1.
           DISPLAY "IN-DECL FUNCTION"
           MOVE "F" TO R
           EXIT FUNCTION.
       END DECLARATIVES.
       M SECTION.
       M1P.
           DIVIDE Z INTO N
           DISPLAY "NOT-REACHED".
       END FUNCTION DNNF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DNNC
           FUNCTION DNNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X.
       01 N PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D1.
           DISPLAY "IN-DECL RESUME"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M1.
           CALL "DNNG"
           DISPLAY "BACK GOBACK"
           CALL "DNNP"
           DISPLAY "BACK EXIT PROGRAM"
           MOVE FUNCTION DNNF TO V
           DISPLAY "BACK EXIT FUNCTION " V
           INVOKE DNNC "M1"
           DISPLAY "BACK EXIT METHOD"
           DIVIDE Z INTO N
           DISPLAY "AFTER RESUME"
           CALL "DNNS"
           DISPLAY "NOT-REACHED"
           STOP RUN.
       END PROGRAM DNNM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNNG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D1.
           DISPLAY "IN-DECL GOBACK"
           GOBACK.
       END DECLARATIVES.
       M SECTION.
       M1.
           DIVIDE Z INTO N
           DISPLAY "NOT-REACHED".
       END PROGRAM DNNG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D1.
           DISPLAY "IN-DECL EXIT PROGRAM"
           EXIT PROGRAM.
       END DECLARATIVES.
       M SECTION.
       M1.
           DIVIDE Z INTO N
           DISPLAY "NOT-REACHED".
       END PROGRAM DNNP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNNS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-HALT.
       D1.
           DISPLAY "IN-DECL DIRECT"
           CALL "DNNT"
           DISPLAY "NOT-REACHED".
       END DECLARATIVES.
       M SECTION.
       M1.
           RAISE EXCEPTION EC-USER-HALT
           DISPLAY "NOT-REACHED".
       END PROGRAM DNNS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DNNT.
       PROCEDURE DIVISION.
       M1.
           DISPLAY "DIRECT STOP"
           STOP RUN.
       END PROGRAM DNNT.
