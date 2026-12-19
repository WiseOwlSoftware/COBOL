      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_3
      *> rules: [2002-GR-14.5.12.1.4-L2.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.4 GRL2.3 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: MAINPROG names class MYEXC in USE AFTER EXCEPTION
      *> OBJECT without declaring it in a REPOSITORY paragraph; a
      *> class-name must be declared there. Otherwise the expected line
      *> is right; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OBJ-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       OBJ-PARA.
           DISPLAY "OBJECT PROPAGATED"
           STOP RUN.
       OO-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-PARA.
           DISPLAY "EC-OO-EXCEPTION"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           CALL "MIDPROG"
           DISPLAY "TOP CONTINUED"
           STOP RUN.
       END PROGRAM MAINPROG.
       >>TURN EC-ALL CHECKING ON
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MIDPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       PROCEDURE DIVISION RAISING FACTORY OF MYEXC.
       MID-PARA.
           CALL "LOWPROG"
           DISPLAY "MIDDLE CONTINUED"
           GOBACK.
       END PROGRAM MIDPROG.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE FACTORY OF MYEXC.
       PROCEDURE DIVISION RAISING FACTORY OF MYEXC.
       LOW-PARA.
           INVOKE MYEXC "GETSELF" RETURNING WS-REF
           GOBACK RAISING WS-REF.
       END PROGRAM LOWPROG.
       IDENTIFICATION DIVISION.
       CLASS-ID. MYEXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETSELF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-REF USAGE OBJECT REFERENCE FACTORY OF MYEXC.
       PROCEDURE DIVISION RETURNING LS-REF.
           SET LS-REF TO SELF
           GOBACK.
       END METHOD GETSELF.
       END FACTORY.
       END CLASS MYEXC.
