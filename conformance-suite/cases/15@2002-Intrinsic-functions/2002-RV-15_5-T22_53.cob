      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_53
      *> rules: [2002-RV-15.5-T22.53, 2014-RV-15.6-T22.60]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 53 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMAX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9.
       01  WS-R-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MAX(3 7 5) TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           MOVE FUNCTION ORD-MAX("C" "A" "B") TO WS-R
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           STOP RUN.
