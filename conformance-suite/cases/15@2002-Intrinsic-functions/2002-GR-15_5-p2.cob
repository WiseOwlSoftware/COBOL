      *>--- conformance-case
      *> id: 2002-GR-15_5-p2
      *> rules: [2002-GR-15.5-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Lint
      *> holds: MAX of alphanumeric args reads the native collating
      *> sequence (no STANDARD-1 PROGRAM COLLATING SEQUENCE), and
      *> DISPLAY WS-N shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTYPES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C    PIC X.
       01 WS-N    PIC 99.
       01 WS-E    PIC Z9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX("A" "C" "B") TO WS-C
           DISPLAY WS-C
           COMPUTE WS-N = FUNCTION MOD(17 5)
               + FUNCTION LENGTH("HELLOWORLD")
           MOVE WS-N TO WS-E
           DISPLAY WS-E
           DISPLAY FUNCTION UPPER-CASE("abc")
           STOP RUN.
