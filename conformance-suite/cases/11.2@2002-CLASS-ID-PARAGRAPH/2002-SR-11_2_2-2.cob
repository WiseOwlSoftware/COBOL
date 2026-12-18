      *>--- conformance-case
      *> id: 2002-SR-11_2_2-2
      *> rules: [2002-SR-11.2.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR2 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DERIVCLS.
       PROCEDURE DIVISION.
           INVOKE DERIVCLS "GREET"
           INVOKE DERIVCLS "HELLO"
           STOP RUN.
       END PROGRAM MAINPRG.
       IDENTIFICATION DIVISION.
       CLASS-ID. BASECLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "BASE GREET".
       END METHOD GREET.
       END FACTORY.
       END CLASS BASECLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. DERIVCLS INHERITS FROM BASECLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "DERIVED HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS DERIVCLS.
