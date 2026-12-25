      *>--- conformance-case
      *> id: 2002-GR-11_6-p1
      *> rules: [2002-GR-11.6-p1, 2014-GR-11.7-p1, 2014-GR-13.1-p1,
      *>    2002-GR-13-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:11.6 p1 (Identification division). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYHI.
       PROCEDURE DIVISION.
           DISPLAY "HI".
       END METHOD SAYHI.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "SAYHI".
           STOP RUN.
       END PROGRAM MAINPROG.
