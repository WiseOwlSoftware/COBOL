      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-9-2
      *> rules: [SR-13.18.49.3-9, 2014-SR-13.18.49.2-9,
      *>    2002-SR-13.16.47.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_below_a_group_without_usage
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2002:13.16.47.2 SR9 (SAME AS clause). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1555 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * §2002:13.16.47.2 SR9: "A group item to which the subject of the
      * entry is subordinate shall not contain a GROUP-USAGE, SIGN, or
      * USAGE clause." OUTER (USAGE BINARY) contains the SAME AS subject W:
      * refused. Control: the citing case 2002-SR-13_16_47_2-9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR9usage.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC.
           05 SA PIC 9(3).
       01  OUTER USAGE BINARY.
<<         05 W SAME AS SRC.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
