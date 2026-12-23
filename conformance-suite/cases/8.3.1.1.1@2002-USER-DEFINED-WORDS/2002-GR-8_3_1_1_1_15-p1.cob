      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_15-p1
      *> rules: [2002-GR-8.3.1.1.1.15-p1, 2014-GR-8.3.1.1.1.15-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.15 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "SAY-TWO"
           INVOKE GREETER "SAY-ONE"
           INVOKE GREETER "SAY-TWO"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAY-ONE.
       PROCEDURE DIVISION.
           DISPLAY "METHOD ONE".
       END METHOD SAY-ONE.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAY-TWO.
       PROCEDURE DIVISION.
           DISPLAY "METHOD TWO".
       END METHOD SAY-TWO.
       END FACTORY.
       END CLASS GREETER.
