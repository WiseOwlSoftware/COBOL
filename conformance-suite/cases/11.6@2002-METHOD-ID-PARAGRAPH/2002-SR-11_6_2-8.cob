      *>--- conformance-case
      *> id: 2002-SR-11_6_2-8
      *> rules: [2002-SR-11.6.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR8 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYHI FINAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "HELLO" TO LS-OUT
           EXIT METHOD.
       END METHOD SAYHI.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(5).
       PROCEDURE DIVISION.
           MOVE SPACES TO WS-MSG
           INVOKE GREETER "SAYHI" RETURNING WS-MSG
           DISPLAY WS-MSG
           STOP RUN.
       END PROGRAM MAINPROG.
