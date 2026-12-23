      *>--- conformance-case
      *> id: 2014-SR-13_18_27_2-1
      *> rules: [2014-SR-13.18.27.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.27.2 SR1 (GLOBAL clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1747 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Refused: GLOBAL on a condition-name entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
          88 C VALUE "Y" GLOBAL.
       PROCEDURE DIVISION.
           STOP RUN.
