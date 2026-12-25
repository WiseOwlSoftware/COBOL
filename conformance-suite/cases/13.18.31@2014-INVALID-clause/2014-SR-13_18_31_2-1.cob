      *>--- conformance-case
      *> id: 2014-SR-13_18_31_2-1
      *> rules: [2002-SR-13.16.29.2-1, 2014-SR-13.18.31.2-1,
      *>    SR-13.18.31.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_31_2-1-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.31.2 SR1 (INVALID clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL9097 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: the subject is of class index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FLAG PIC X VALUE "N".
<<     01 A USAGE INDEX INVALID WHEN WS-FLAG = "Y".
       PROCEDURE DIVISION.
           STOP RUN.
