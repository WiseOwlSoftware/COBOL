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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the test DISPLAYs LS-N, an unedited numeric
      *> item (PIC 9). The method without a configuration section is the
      *> form 12.2.2 SR2 permits; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Greeter.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC X.
       PROCEDURE DIVISION USING LS-N.
           DISPLAY "HELLO " LS-N.
       END METHOD HELLO.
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
       01 WS-N PIC X VALUE "7".
       PROCEDURE DIVISION.
           INVOKE Greeter "HELLO" USING WS-N
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
