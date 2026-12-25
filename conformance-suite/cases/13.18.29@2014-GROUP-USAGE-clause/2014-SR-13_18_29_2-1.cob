      *>--- conformance-case
      *> id: 2014-SR-13_18_29_2-1
      *> rules: [SR-13.18.29.3-1, 2014-SR-13.18.29.2-1,
      *>    2002-SR-13.16.27.2-1]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the type declaration T, which writes GROUP-USAGE and STRONG, and G, which TYPE T makes strongly typed"}
      *> control: group_usage_on_a_weakly_typed_group
      *> source-format: fixed
      *>---
      *> §2014:13.18.29.2 SR1 (GROUP-USAGE clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1653 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: the STRONG typedef entry itself has GROUP-USAGE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 T IS TYPEDEF STRONG GROUP-USAGE NATIONAL.
          05 A PIC N(2).
<<     01 G TYPE T.
       PROCEDURE DIVISION.
           STOP RUN.
