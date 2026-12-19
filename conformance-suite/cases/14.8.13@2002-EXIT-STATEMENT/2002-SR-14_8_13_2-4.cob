      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-4
      *> rules: [2002-SR-14.8.13.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.2 SR4 (EXIT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> §2002:14.8.4.2 SR11: a BY REFERENCE identifier-2 shall not be a
      *> data item of class object, so CALL "SUBP" USING Y, implied BY
      *> REFERENCE, is not valid 2002 COBOL; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> MAINP comes first (kb/Work PB7262): the program a run unit
      *> starts with is the implementor's (WiseOwl COBOL and GnuCOBOL
      *> start the group's first program), and a raise from a program
      *> not under the control of a calling runtime element is
      *> ignored (§2002:14.8.17.3 GR2, §2002:14.8.13.3 GR5).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXC.
       EXC-PARA.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUBP"
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE EXC.
       PROCEDURE DIVISION RAISING EXC.
           INVOKE EXC "New" RETURNING X
           DISPLAY "RAISING"
           EXIT PROGRAM RAISING X.
       END PROGRAM SUBP.
