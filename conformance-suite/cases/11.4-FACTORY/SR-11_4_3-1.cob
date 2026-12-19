      *>--- conformance-case
      *> id: SR-11_4_3-1
      *> rules: [SR-11.4.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.4.3 SR1 (FACTORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS.
       PROCEDURE DIVISION.
           INVOKE CLS "GREET"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       END METHOD GREET.
       END INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS IFACE.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY GREET".
       END METHOD GREET.
       END FACTORY.
       END CLASS CLS.
