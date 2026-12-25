      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p1-2
      *> rules: [2002-SR-8.4.5.4-p1, 2014-SR-8.4.5-p2,
      *>    2014-SR-8.4.5.4-p1, 2002-SR-8.4.5-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.4 p1 (Scope of names). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w2 by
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
           CALL "GREET"
               ON EXCEPTION DISPLAY "GREET IS NOT A PROGRAM"
               NOT ON EXCEPTION DISPLAY "CALL FOUND GREET"
           END-CALL
           STOP RUN.
       END PROGRAM MAINPROG.
