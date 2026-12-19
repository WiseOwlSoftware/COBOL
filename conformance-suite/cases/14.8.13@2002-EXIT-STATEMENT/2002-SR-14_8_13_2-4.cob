      *>--- conformance-case
      *> id: 2002-SR-14_8_13_2-4
      *> rules: [2002-SR-14.8.13.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.2 SR4 (EXIT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: SR4
      *> 'Identifier-1 is a sending operand.' The expected CAUGHT comes
      *> from GR3 b) and the USE rules; this program cannot show whether
      *> X is read as a sender and left unchanged; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS EXC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE EXC.
       PROCEDURE DIVISION USING X RAISING EXC.
           INVOKE EXC "New" RETURNING X
           DISPLAY "RAISING"
           EXIT PROGRAM RAISING X.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS EXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y USAGE OBJECT REFERENCE EXC.
       PROCEDURE DIVISION.
       DECLARATIVES.
       EXC-HANDLER SECTION.
           USE AFTER EXCEPTION OBJECT EXC.
       EXC-PARA.
           DISPLAY "CAUGHT"
           IF Y = EXCEPTION-OBJECT
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           CALL "SUBP" USING Y
           DISPLAY "NOT RAISED"
           STOP RUN.
       END PROGRAM MAINP.
