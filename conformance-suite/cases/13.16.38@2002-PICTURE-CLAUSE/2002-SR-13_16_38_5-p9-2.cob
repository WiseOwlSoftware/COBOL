      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-p9-2
      *> rules: [2002-SR-13.16.38.5-p9, 2014-SR-13.18.40.5-p9,
      *>    SR-13.18.40.6-p10, 2014-SR-13.18.40.2-2, 2002-SR-13.16.38.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_16_38_5-T12_2
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.5 p9 (PICTURE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1673 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T12BAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> Table 12 row Z, column 9 is blank: no '9' may precede a 'Z'.
<<     01  LOC-ITEM PICTURE 9Z LOCALE SIZE IS 6.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NOT REFUSED"
           STOP RUN.
