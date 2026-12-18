      *>--- conformance-case
      *> id: 2002-SR-11_6_2-4-legal
      *> rules: [2002-SR-11.6.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR4 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENTCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "PARENT GREET".
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "PARENT HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS PARENTCLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDCLS INHERITS PARENTCLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTCLS
           CLASS CHILDCLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "CHILD GREET".
       END METHOD GREET.
       IDENTIFICATION DIVISION.
       METHOD-ID. EXTRA.
       PROCEDURE DIVISION.
           DISPLAY "CHILD EXTRA".
       END METHOD EXTRA.
       END FACTORY.
       END CLASS CHILDCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CHILDCLS.
       PROCEDURE DIVISION.
           INVOKE CHILDCLS "GREET"
           INVOKE CHILDCLS "HELLO"
           INVOKE CHILDCLS "EXTRA"
           STOP RUN.
       END PROGRAM MAINPROG.
