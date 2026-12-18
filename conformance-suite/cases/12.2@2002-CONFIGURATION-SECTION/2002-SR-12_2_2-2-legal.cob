      *>--- conformance-case
      *> id: 2002-SR-12_2_2-2-legal
      *> rules: [2002-SR-12.2.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.2 SR2 (Configuration section). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Greeter.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Greeter.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Hello.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 9.
       PROCEDURE DIVISION USING LS-N.
           DISPLAY "HELLO " LS-N.
       END METHOD Hello.
       END FACTORY.
       END CLASS Greeter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Greeter.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           INVOKE Greeter "Hello" USING WS-N
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
