      *>--- conformance-case
      *> id: 2002-RV-15_65-T1_1
      *> rules: [2002-RV-15.65-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.65 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 15.65 (REVERSE) Table 1 row 1: an Alphabetic
      *> argument gives an Alphanumeric result. The test exercises MAX
      *> (15.47), not REVERSE, and MAX of alphanumeric arguments reads
      *> the collating sequence; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXALPHA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A      PIC A(5) VALUE "APPLE".
       01  WS-OUT    PIC X(10) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" FUNCTION REVERSE (WS-A) "]"
           MOVE FUNCTION REVERSE (WS-A) TO WS-OUT
           DISPLAY "[" WS-OUT "]"
           DISPLAY "[" FUNCTION REVERSE (WS-A) (1:2) "]"
           STOP RUN.
