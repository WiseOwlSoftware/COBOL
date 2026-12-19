      *>--- conformance-case
      *> id: 2002-SR-8_4_2_4_2-4
      *> rules: [2002-SR-8.4.2.4.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.4.2 SR4 (Inline method invocation). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.7.4: the invocation operator '::' shall be immediately
      *> preceded and followed by a separator space; CALC::"GREET" lacks
      *> both spaces, so the program is not valid 2002 COBOL; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
           MOVE "HELLO" TO R
           GOBACK.
       END METHOD GREET.
       END FACTORY.
       END CLASS CALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS PIC X(7).
       PROCEDURE DIVISION.
           MOVE CALC :: "GREET" TO WS
           DISPLAY "[" WS "]"
           STOP RUN.
       END PROGRAM MAINP.
