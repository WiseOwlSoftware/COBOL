      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_2-2
      *> rules: [2002-RV-15.51-T1.2, 2014-RV-15.59-T1.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINALNUM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A1 PIC X(3) VALUE "BAD".
       01 WS-A2 PIC X(3) VALUE "ADD".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF
               (FUNCTION MIN(WS-A1 WS-A2))).
           STOP RUN.
