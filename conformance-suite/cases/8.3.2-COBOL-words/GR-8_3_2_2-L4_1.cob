      *>--- conformance-case
      *> id: GR-8_3_2_2-L4_1
      *> rules: [GR-8.3.2.2-L4.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.2.2 GRL4.1 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAY-HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM FACTORY"
           GOBACK.
       END METHOD SAY-HELLO.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "say-hello"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
