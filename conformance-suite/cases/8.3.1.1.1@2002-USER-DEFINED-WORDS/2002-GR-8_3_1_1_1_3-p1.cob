      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_3-p1
      *> rules: [2002-GR-8.3.1.1.1.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.3 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Line
      *> 15 DISPLAYs LS-N, an unedited numeric item (PIC 9(2)); its
      *> displayed form is the implementor's (14.9.11.4 GR1). This
      *> breaks the suite's portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC X(2).
       PROCEDURE DIVISION USING LS-N.
           DISPLAY "HELLO " LS-N.
       END METHOD HELLO.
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
       01 WS-N PIC X(2) VALUE "07".
       PROCEDURE DIVISION.
           INVOKE GREETER "HELLO" USING WS-N.
           MOVE "42" TO WS-N.
           INVOKE GREETER "HELLO" USING WS-N.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM MAINPROG.
