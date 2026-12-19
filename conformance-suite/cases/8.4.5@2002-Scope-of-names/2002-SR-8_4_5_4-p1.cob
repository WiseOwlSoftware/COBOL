      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p1
      *> rules: [2002-SR-8.4.5.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.4 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> §8.7.4: 'The invocation operator is the two contiguous COBOL
      *> characters '::', which shall be immediately preceded and
      *> followed by a separator space.'; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-RESULT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-RESULT.
           MOVE "HELLO" TO LS-RESULT.
       END METHOD GREET.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE GREETER "GREET" RETURNING WS-R
           DISPLAY WS-R
           MOVE SPACES TO WS-R
           MOVE GREETER :: "GREET" TO WS-R
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM MAINPROG.
