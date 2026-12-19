      *>--- conformance-case
      *> id: 2002-RV-15_45-T1_1
      *> rules: [2002-RV-15.45-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.45 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WEAK: 15.45 (LOWER-CASE) Table 1 row 1: an Alphabetic
      *> argument gives an Alphanumeric function. The test calls REVERSE
      *> (15.65) and never references LOWER-CASE; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC A(5) VALUE "ABCDE".
       01 WX PIC X(3) VALUE SPACES.
       01 WY PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOWER-CASE(WA)(2:3) TO WX
           DISPLAY WX
           MOVE FUNCTION LOWER-CASE(WA) TO WY
           DISPLAY WY
           STOP RUN.
