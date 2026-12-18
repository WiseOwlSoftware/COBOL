      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_4
      *> rules: [2002-GR-14.5.12.1.4-L2.4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.4 GRL2.4 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. EXC1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXC1.
       IDENTIFICATION DIVISION.
       CLASS-ID. OTHER1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS OTHER1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC1
           CLASS OTHER1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RAISING EXC1.
       MAIN-PARA.
           INVOKE OTHER1 "NEW" RETURNING OBJ
           DISPLAY "IN SUB"
           GOBACK RAISING OBJ.
       END PROGRAM SUB1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OO-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-PARA.
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUB1"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM MAIN1.
