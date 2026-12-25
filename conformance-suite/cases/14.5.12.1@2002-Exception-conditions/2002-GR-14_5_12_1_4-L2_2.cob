      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_2
      *> rules: [2002-GR-14.5.12.1.4-L2.2, 2014-GR-14.6.12.1.4-L2.2,
      *>    2014-GR-14.6.12.1-p1, 2002-GR-14.5.12.1-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4 GRL2.2 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Per GRL2.2, the USE OBJECT MYEXC declarative in the
      *> activating MAINP runs, then the CALL completes normally. But
      *> the first program, so the one started, is SUBP; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MYEXC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS MYEXC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       EXC-PARA.
           DISPLAY "HANDLED".
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           CALL "SUBP"
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXC-OBJ USAGE OBJECT REFERENCE MYEXC.
       PROCEDURE DIVISION RAISING MYEXC.
       SUB-PARA.
           INVOKE MYEXC "NEW" RETURNING EXC-OBJ
           DISPLAY "RAISING"
           GOBACK RAISING EXC-OBJ.
       END PROGRAM SUBP.
