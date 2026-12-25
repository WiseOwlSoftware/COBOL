      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_1-2
      *> rules: [2002-GR-14.5.12.1.4-L2.1, 2014-GR-14.6.12.1.4-L2.1,
      *>    GR-14.6.13.1.5-L2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4 GRL2.1 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCA INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXCB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OBJ-SEC SECTION.
           USE AFTER EXCEPTION OBJECT EXCB.
       OBJ-PARA.
           DISPLAY "OBJECT DECLARATIVE"
           STOP RUN.
       OO-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-PARA.
           DISPLAY "EC-OO-EXCEPTION DECLARATIVE"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE CALL"
           CALL "SUBP"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXCA
           CLASS EXCB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE EXCB.
       PROCEDURE DIVISION RAISING EXCA.
       DECLARATIVES.
       SUB-SEC SECTION.
           USE AFTER EXCEPTION OBJECT EXCB.
       SUB-DP.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       SUB-MAIN SECTION.
       SUB-PARA.
           INVOKE EXCB "NEW" RETURNING OB
           RAISE OB
           DISPLAY "NOT REACHED IN SUB"
           GOBACK.
       END PROGRAM SUBP.
