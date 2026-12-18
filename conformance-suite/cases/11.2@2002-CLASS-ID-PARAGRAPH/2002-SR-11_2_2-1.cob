      *>--- conformance-case
      *> id: 2002-SR-11_2_2-1
      *> rules: [2002-SR-11.2.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR1 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER AS "GREETER-X".
       PROCEDURE DIVISION.
           INVOKE GREETER "HELLO"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER AS "GREETER-X".
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM FACTORY".
       END METHOD HELLO.
       END FACTORY.
       END CLASS GREETER.
