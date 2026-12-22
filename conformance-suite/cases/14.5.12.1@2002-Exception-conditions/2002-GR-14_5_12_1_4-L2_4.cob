      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_4-L2_4
      *> rules: [2002-GR-14.5.12.1.4-L2.4, 2014-GR-14.6.12.1.4-L2.4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.4 GRL2.4 (Exception conditions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Otherwise, execution of the EXIT or GOBACK
      *> statement in the activated element is as if EXCEPTION
      *> EC-OO-EXCEPTION were specified in the RAISING phrase; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> MAIN1 comes first (kb/Work PB7262): the program a run unit
      *> starts with is the implementor's (WiseOwl COBOL and GnuCOBOL
      *> start the group's first program), and a raise from a program
      *> not under the control of a calling runtime element is
      *> ignored (§2002:14.8.17.3 GR2, §2002:14.8.13.3 GR5).
       >>TURN EC-OO-EXCEPTION CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. EXC1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXC1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(15).
       PROCEDURE DIVISION.
       DECLARATIVES.
       OO-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
       OO-PARA.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-X
           DISPLAY WS-X
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUB1"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM MAIN1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE EXC1.
       PROCEDURE DIVISION RAISING EXC1.
       MAIN-PARA.
           INVOKE EXC1 "NEW" RETURNING OBJ
           DISPLAY "IN SUB"
           GOBACK RAISING OBJ.
       END PROGRAM SUB1.
