      *>--- conformance-case
      *> id: SR-11_3_3-5
      *> rules: [SR-11.3.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.3.3 SR5 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BASECLS.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "GREET FROM BASECLS".
       END METHOD GREET.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO IS BASECLS".
       END METHOD WHO.
       END FACTORY.
       END CLASS BASECLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. DERIVCLS INHERITS FROM BASECLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "WHO IS DERIVCLS".
       END METHOD WHO.
       END FACTORY.
       END CLASS DERIVCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS
           CLASS DERIVCLS.
       PROCEDURE DIVISION.
           INVOKE DERIVCLS "GREET"
           INVOKE DERIVCLS "WHO"
           INVOKE BASECLS "WHO"
           STOP RUN.
       END PROGRAM MAINPROG.
