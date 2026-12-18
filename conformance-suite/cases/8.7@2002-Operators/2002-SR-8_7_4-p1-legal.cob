      *>--- conformance-case
      *> id: 2002-SR-8_7_4-p1-legal
      *> rules: [2002-SR-8.7.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.4 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       PROCEDURE DIVISION.
           MOVE CALC :: "GETVAL" TO W
           DISPLAY "RESULT=" W
           STOP RUN.
       END PROGRAM MAINPROG.
