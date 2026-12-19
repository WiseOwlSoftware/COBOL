      *>--- conformance-case
      *> id: SR-11_8_3-2
      *> rules: [SR-11.8.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.8.3 SR2 (OBJECT paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. GREETER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       END METHOD GREET.
       END INTERFACE GREETER.
       IDENTIFICATION DIVISION.
       CLASS-ID. HELLO INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE GREETER.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS GREETER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM OBJECT".
       END METHOD GREET.
       END OBJECT.
       END CLASS HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS HELLO
           INTERFACE GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE GREETER.
       PROCEDURE DIVISION.
           INVOKE HELLO "NEW" RETURNING G
           INVOKE G "GREET"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPGM.
