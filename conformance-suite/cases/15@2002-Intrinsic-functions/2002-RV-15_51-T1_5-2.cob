      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_5-2
      *> rules: [2002-RV-15.51-T1.5, 2014-RV-15.59.3-1,
      *>    2014-RV-15.59-T1.5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.51 Table 1 row 5 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N1 PIC N(3) VALUE N"BAD".
       01 WS-N2 PIC N(3) VALUE N"ADD".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION DISPLAY-OF(FUNCTION MIN(WS-N1 WS-N2)).
           STOP RUN.
