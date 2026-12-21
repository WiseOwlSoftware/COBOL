      *>--- conformance-case
      *> id: SR-14_2_2-11
      *> rules: [SR-14.2.2-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.2 SR11 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. GREETER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-OUT.
       END METHOD GREET.
       END INTERFACE GREETER.
       IDENTIFICATION DIVISION.
       CLASS-ID. HELLO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE GREETER.
       IDENTIFICATION DIVISION.
       FACTORY.
           IMPLEMENTS GREETER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "HELLO" TO LS-OUT
           GOBACK.
       END METHOD GREET.
       END FACTORY.
       END CLASS HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS HELLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC X(5).
       PROCEDURE DIVISION.
           INVOKE HELLO "GREET" RETURNING WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
       END PROGRAM MAINPROG.
