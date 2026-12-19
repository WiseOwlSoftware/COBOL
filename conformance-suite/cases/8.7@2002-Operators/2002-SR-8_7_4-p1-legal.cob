      *>--- conformance-case
      *> id: 2002-SR-8_7_4-p1-legal
      *> rules: [2002-SR-8.7.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.4 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rule: the test DISPLAYs W, an unedited numeric PIC 9(3) item,
      *> whose device form 14.9.11.4 GR 1 leaves to the implementor; its
      *> :: use is otherwise legal; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * Inline method invocation with :: between separator spaces
       IDENTIFICATION DIVISION.
       CLASS-ID. CALC.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 42 TO R
           EXIT METHOD.
       END METHOD GETVAL.
       END FACTORY.
       END CLASS CALC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3) VALUE 0.
       01 WX PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE CALC :: "GETVAL" TO W
           MOVE W TO WX
           DISPLAY "RESULT=" WX
           STOP RUN.
       END PROGRAM MAINPROG.
