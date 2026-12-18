      *>--- conformance-case
      *> id: 2002-SR-11_2_2-3
      *> rules: [2002-SR-11.2.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.2.2 SR3 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENT-CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENT-CLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "GREET FROM PARENT".
       END METHOD GREET.
       END FACTORY.
       END CLASS PARENT-CLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILD-CLS INHERITS PARENT-CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENT-CLS
           CLASS CHILD-CLS.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO FROM CHILD".
       END METHOD WHO.
       END FACTORY.
       END CLASS CHILD-CLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAIN-PROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CHILD-CLS.
       PROCEDURE DIVISION.
           INVOKE CHILD-CLS "GREET"
           INVOKE CHILD-CLS "WHO"
           STOP RUN.
       END PROGRAM MAIN-PROG.
