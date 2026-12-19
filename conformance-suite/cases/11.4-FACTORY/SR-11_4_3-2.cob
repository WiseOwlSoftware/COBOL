      *>--- conformance-case
      *> id: SR-11_4_3-2
      *> rules: [SR-11.4.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.4.3 SR2 (FACTORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER
           INTERFACE IGREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION.
           INVOKE GREETER "GREET" RETURNING R
           DISPLAY R
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 MSG PIC X(5).
       PROCEDURE DIVISION RETURNING MSG.
       END METHOD GREET.
       END INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       FACTORY.
           IMPLEMENTS IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 MSG PIC X(5).
       PROCEDURE DIVISION RETURNING MSG.
           MOVE "HELLO" TO MSG
           GOBACK.
       END METHOD GREET.
       END FACTORY.
       END CLASS GREETER.
