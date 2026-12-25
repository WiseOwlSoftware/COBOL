      *>--- conformance-case
      *> id: 2014-SR-12_3_5_2-3
      *> rules: [2014-SR-12.3.5.2-3, 2002-SR-12.2.5.2-3, SR-12.3.6.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_3_5_2-3-control
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.5.2 SR3 (OBJECT-COMPUTER paragraph). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL1664 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19LOC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
<<         CHARACTER CLASSIFICATION FOR NATIONAL IS NOLOC.
       SPECIAL-NAMES.
           LOCALE TR IS SUITE-LOCALE.
       PROCEDURE DIVISION.
           DISPLAY "RUN"
           STOP RUN.
