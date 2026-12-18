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
      *> from the audit's draft, confirmed by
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
           MOVE CALC::"GREET" TO WS
           DISPLAY "[" WS "]"
           STOP RUN.
       END PROGRAM MAINP.
