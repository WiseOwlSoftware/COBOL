      *>--- conformance-case
      *> id: 2014-SR-12_3_5_2-1
      *> rules: [2014-SR-12.3.5.2-1, 2002-SR-12.2.5.2-1, SR-12.3.6.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_3_5_2-1-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.5.2 SR1 (OBJECT-COMPUTER paragraph). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL5989 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19PCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         PROGRAM COLLATING SEQUENCE IS NAT-A.
       SPECIAL-NAMES.
           ALPHABET NAT-A FOR NATIONAL IS N"B" N"A".
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
