      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_2
      *> rules: [2002-RV-15.51-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 15.51 (MIN) Table 1: Alphanumeric | Alphanumeric.
      *> The test exercises MAX (15.47), not MIN, and orders 'ABC'/'ABD'
      *> in the native collating sequence; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXALTYP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A    PIC X(3) VALUE "ABD".
       01 WS-B    PIC X(3) VALUE "ABC".
       01 WS-RES  PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION MIN(WS-A WS-B) TO WS-RES
           DISPLAY "[" WS-RES "]"
           DISPLAY FUNCTION MIN(WS-A WS-B)
           IF FUNCTION MIN(WS-A WS-B) = "ABC"
               DISPLAY "ALNUM"
           END-IF
           STOP RUN.
