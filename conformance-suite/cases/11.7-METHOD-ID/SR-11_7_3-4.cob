      *>--- conformance-case
      *> id: SR-11_7_3-4
      *> rules: [SR-11.7.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.7.3 SR4 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "A HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS ACLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. BCLS INHERITS FROM ACLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "B GREET".
       END METHOD GREET.
       END FACTORY.
       END CLASS BCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS
           CLASS BCLS.
       PROCEDURE DIVISION.
           INVOKE BCLS "HELLO"
           INVOKE BCLS "GREET"
           STOP RUN.
       END PROGRAM MAINPGM.
