      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_48-2
      *> rules: [2002-SR-8.10-T1.48, 2014-SR-8.10-T1.66]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 48 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D48.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STATEMENT PIC X(3) VALUE "ABC".
       01 T PIC X(3) VALUE "ABC".
       01 N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H1.
           DISPLAY "HANDLED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY STATEMENT
           MOVE T(N:1) TO STATEMENT
           DISPLAY "AFTER"
           STOP RUN.
