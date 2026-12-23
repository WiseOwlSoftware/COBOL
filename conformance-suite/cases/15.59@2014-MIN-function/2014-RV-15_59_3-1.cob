      *>--- conformance-case
      *> id: 2014-RV-15_59_3-1
      *> rules: [2014-RV-15.59.3-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.59.3 RV1 (MIN function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> MIN compares in the program collating sequences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS REV
                                      FOR NATIONAL IS NREV.
       SPECIAL-NAMES.
           ALPHABET REV FOR ALPHANUMERIC IS "Z" "B" "A"
           ALPHABET NREV FOR NATIONAL IS N"Z" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1  PIC X VALUE "A".
       01  N1  PIC N VALUE N"A".
       PROCEDURE DIVISION.
           DISPLAY "AN=" FUNCTION MIN("A" "B" "Z")
           DISPLAY "AN2=" FUNCTION MIN(W1 "B")
           DISPLAY "NAT=" FUNCTION MIN(N"A" N"B" N"Z")
           DISPLAY "NAT2=" FUNCTION MIN(N1 N"B")
           STOP RUN.
