      *>--- conformance-case
      *> id: SR-14_9_39_3-11
      *> rules: [SR-14.9.39.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR11 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.39.3 SR11) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. GREETER.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-TEXT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-TEXT.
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
       01 LS-TEXT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-TEXT.
           MOVE "HELLO" TO LS-TEXT.
       END METHOD GREET.
       END FACTORY.
       END CLASS HELLO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS HELLO
           INTERFACE GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REF USAGE OBJECT REFERENCE GREETER.
       01 WS-TEXT PIC X(5).
       PROCEDURE DIVISION.
           SET WS-REF TO HELLO
           INVOKE WS-REF "GREET" RETURNING WS-TEXT
           DISPLAY WS-TEXT
           STOP RUN.
       END PROGRAM MAINPROG.
