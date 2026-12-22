      *>--- conformance-case
      *> id: 2014-SR-12_3_5_2-2-legal
      *> rules: [2014-SR-12.3.5.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.5.2 SR2 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19PCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT-A.
       SPECIAL-NAMES.
           ALPHABET NAT-A FOR NATIONAL IS N"B" N"A".
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
