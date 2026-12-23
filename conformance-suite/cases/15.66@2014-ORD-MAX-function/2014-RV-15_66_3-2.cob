      *>--- conformance-case
      *> id: 2014-RV-15_66_3-2
      *> rules: [2014-RV-15.66.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.66.3 RV2 (ORD-MAX function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> ORD-MAX in the national program collating sequence.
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
       01  R   PIC 9(5).
       01  E   PIC Z(4)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MAX(N"Z" N"A" N"B") TO R
           MOVE R TO E
           DISPLAY E
           STOP RUN.
