      *>--- conformance-case
      *> id: 2002-SR-8_4_2_8_2-5
      *> rules: [2002-SR-8.4.2.8.2-5, 2014-SR-8.4.2.8.2-5,
      *>    2014-FMT-8.4.2.8.1, 2002-FMT-8.4.2.8.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.8.2 SR5 (SELF and SUPER). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSA.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "A-WHO".
       END METHOD WHO.
       END FACTORY.
       END CLASS CLSA.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSB.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "B-WHO".
       END METHOD WHO.
       END FACTORY.
       END CLASS CLSB.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLSC INHERITS CLSA CLSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLSA
           CLASS CLSB.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C-WHO"
           INVOKE CLSB OF SUPER "WHO"
           INVOKE CLSA OF SUPER "WHO".
       END METHOD WHO.
       END FACTORY.
       END CLASS CLSC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLSC.
       PROCEDURE DIVISION.
           INVOKE CLSC "WHO"
           STOP RUN.
       END PROGRAM MAINPROG.
