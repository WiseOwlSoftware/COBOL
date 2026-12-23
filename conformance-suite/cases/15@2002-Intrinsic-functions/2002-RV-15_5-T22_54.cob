      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_54
      *> rules: [2002-RV-15.5-T22.54, 2014-RV-15.6-T22.61]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 54 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ORD-MIN(5 3 8)
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = FUNCTION ORD-MIN("C" "B" "A")
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
