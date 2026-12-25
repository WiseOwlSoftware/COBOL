      *>--- conformance-case
      *> id: SR-14_9_23_3-8
      *> rules: [SR-14.9.23.3-8, 2014-GR-14.9.22.3-2, 2014-SR-14.9.22.2-4,
      *>    2014-SR-14.9.22.2-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.23.3 SR8 (INVOKE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.23.3 SR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "HELLO" TO LS-OUT.
       END METHOD GREET.
       END OBJECT.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OBJ  USAGE OBJECT REFERENCE.
       01 WS-NAME PIC X(5) VALUE "GREET".
       01 WS-RES  PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE GREETER "NEW" RETURNING WS-OBJ
           INVOKE WS-OBJ WS-NAME RETURNING WS-RES
           DISPLAY WS-RES
           STOP RUN.
       END PROGRAM MAINPROG.
