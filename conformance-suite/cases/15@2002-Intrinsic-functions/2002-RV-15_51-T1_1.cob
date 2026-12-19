      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_1
      *> rules: [2002-RV-15.51-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: §15.51 T1 row 1: Alphabetic | Alphanumeric. MIN/MAX
      *> of APPLE and PEACH depend on where A and P sit in the program
      *> collating sequence, which this test never fixes; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHMX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A1      PIC A(5) VALUE "APPLE".
       01 WS-A2      PIC A(5) VALUE "PEACH".
       01 WS-RESULT  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MAX (WS-A1 WS-A2) TO WS-RESULT
           DISPLAY WS-RESULT
           MOVE FUNCTION MIN (WS-A1 WS-A2) TO WS-RESULT
           DISPLAY WS-RESULT
           STOP RUN.
