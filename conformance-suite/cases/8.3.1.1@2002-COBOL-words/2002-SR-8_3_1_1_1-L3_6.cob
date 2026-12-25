      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-L3_6
      *> rules: [2002-SR-8.3.1.1.1-L3.6, 2014-SR-8.3.1.1.1-L3.6,
      *>    2002-SR-8.3.1.1.1-p13, 2014-SR-8.3.1.1.1-p13, SR-8.3.2.2-p13,
      *>    SR-8.3.2.2-L3.6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1 SRL3.6 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAYHI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC X(5).
       PROCEDURE DIVISION RETURNING RES.
           MOVE "HELLO" TO RES.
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
       01 W PIC X(5).
       PROCEDURE DIVISION.
           INVOKE GREETER "SAYHI" RETURNING W
           DISPLAY W
           MOVE SPACES TO W
           MOVE GREETER :: "SAYHI" TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINPROG.
