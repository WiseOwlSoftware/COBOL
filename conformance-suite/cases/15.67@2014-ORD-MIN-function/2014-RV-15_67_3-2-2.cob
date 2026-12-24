      *>--- conformance-case
      *> id: 2014-RV-15_67_3-2-2
      *> rules: [2014-RV-15.67.3-2]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.67.3 RV2 (ORD-MIN function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
      *> §2014:15.67.3 RV2: locale-based comparison (§2014:8.8.4.1.1.6.2,
      *> §2014:8.8.4.1.1.8.2) where the program collating sequence is
      *> locale based. In en_US "a" sorts before "B" and "C"; in the
      *> native sequence it is the greatest of the three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS ASEQ NSEQ.
       SPECIAL-NAMES.
           ALPHABET ASEQ FOR ALPHANUMERIC IS LOCALE LUS
           ALPHABET NSEQ FOR NATIONAL IS LOCALE LUS
           LOCALE LUS IS "en_US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MIN("B" "a" "C") TO R
           DISPLAY "ALNUM=" R
           MOVE FUNCTION ORD-MIN(N"B" N"a" N"C") TO R
           DISPLAY "NAT=" R
           STOP RUN.
