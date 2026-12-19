      *>--- conformance-case
      *> id: 2002-RV-15_47-T1_2
      *> rules: [2002-RV-15.47-T1.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.47 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Table 1 row 2: Alphanumeric arguments give an
      *> Alphanumeric MAX. But MAX of alphanumeric arguments reads the
      *> native collating sequence, which the program leaves unfixed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXALPHA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A     PIC X(5) VALUE "APPLE".
       01  W-B     PIC X(4) VALUE "PEAR".
       01  W-C     PIC X(3) VALUE "FIG".
       01  W-OUT   PIC X(6) VALUE ALL "*".
       PROCEDURE DIVISION.
           DISPLAY "[" FUNCTION MAX(W-A W-B W-C) "]"
           MOVE FUNCTION MAX(W-C W-A) TO W-OUT
           DISPLAY "[" W-OUT "]"
           STOP RUN.
