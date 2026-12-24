      *>--- conformance-case
      *> id: 2014-SR-12_3_5_2-3-legal
      *> rules: [2014-SR-12.3.5.2-3]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.5.2 SR3 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19LOC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION FOR NATIONAL IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
