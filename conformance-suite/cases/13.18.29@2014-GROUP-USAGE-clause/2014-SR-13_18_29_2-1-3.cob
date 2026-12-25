      *>--- conformance-case
      *> id: 2014-SR-13_18_29_2-1-3
      *> rules: [SR-13.18.29.3-1, 2014-SR-13.18.29.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: group_usage_over_a_fixed_table
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.29.2 SR1 (GROUP-USAGE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1653 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: the subject is a variable-length group (dynamic-capacity table).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 G GROUP-USAGE NATIONAL.
          05 A PIC N OCCURS DYNAMIC CAPACITY IN C.
       PROCEDURE DIVISION.
           STOP RUN.
