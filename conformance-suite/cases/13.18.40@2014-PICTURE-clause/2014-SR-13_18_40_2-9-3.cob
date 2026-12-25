      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-9-3
      *> rules: [2014-SR-13.18.40.2-9, 2002-SR-13.16.38.2-10,
      *>    SR-13.18.40.3-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002u-pic-cd-sign-currency-forms-ws
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR9 (PICTURE clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1658 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R103.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC 9E+9E+9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
