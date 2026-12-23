      *>--- conformance-case
      *> id: 2014-RV-15_67_3-2
      *> rules: [2014-RV-15.67.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.67.3 RV2 (ORD-MIN function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:15.67.3 RV2: national operands compare by the national
      *> PROGRAM COLLATING SEQUENCE (simple conditions), C < B < A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMINN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NSEQ.
       SPECIAL-NAMES.
           ALPHABET NSEQ FOR NATIONAL IS N"C" N"B" N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MIN(N"A" N"B" N"C") TO R
           DISPLAY "NAT-PCS=" R
           MOVE FUNCTION ORD-MIN(N"C" N"A") TO R
           DISPLAY "NAT-PCS2=" R
           STOP RUN.
