      *>--- conformance-case
      *> id: 2002-GR-8_4_2_4_3-2
      *> rules: [2002-GR-8.4.2.4.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.4.3 GR2 (Inline method invocation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.4.2 SR1: working-storage 'may be specified only in a factory
      *> definition or an instance definition, but not in a method
      *> definition.' GR2: resumption point is next statement; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. MYEXC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS MYEXC.
       IDENTIFICATION DIVISION.
       CLASS-ID. WORKER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS MYEXC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BOOM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 EX OBJECT REFERENCE MYEXC.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R RAISING MYEXC.
           MOVE 1 TO R
           INVOKE MYEXC "NEW" RETURNING EX
           RAISE EX
           EXIT METHOD.
       END METHOD BOOM.
       END FACTORY.
       END CLASS WORKER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WORKER
           CLASS MYEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC SECTION.
           USE AFTER EXCEPTION OBJECT MYEXC.
       EXC-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN-S SECTION.
       M1.
           DISPLAY "START"
           MOVE WORKER :: "BOOM" TO N
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM MAINP.
