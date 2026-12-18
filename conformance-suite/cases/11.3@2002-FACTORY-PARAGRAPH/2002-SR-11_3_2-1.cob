      *>--- conformance-case
      *> id: 2002-SR-11_3_2-1
      *> rules: [2002-SR-11.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.3.2 SR1 (FACTORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       END METHOD GREET.
       END INTERFACE IFACT.
       IDENTIFICATION DIVISION.
       CLASS-ID. CFACT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACT.
       IDENTIFICATION DIVISION.
       FACTORY.
           IMPLEMENTS IFACT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY GREET".
       END METHOD GREET.
       END FACTORY.
       END CLASS CFACT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CFACT.
       PROCEDURE DIVISION.
           INVOKE CFACT "GREET".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINP.
