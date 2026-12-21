      *>--- conformance-case
      *> id: FMT-11_8_2
      *> rules: [FMT-11.8.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.8.2 (OBJECT paragraph). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       END METHOD GREET.
       END INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IGREET.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IGREET.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM GREETER".
       END METHOD GREET.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER
           INTERFACE IGREET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE IGREET.
       PROCEDURE DIVISION.
           INVOKE GREETER "NEW" RETURNING G
           INVOKE G "GREET"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINP.
