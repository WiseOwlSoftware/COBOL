      *>--- conformance-case
      *> id: 2002-SR-13_14_2-1
      *> rules: [2002-SR-13.14.2-1, 2014-SR-13.16.2-1,
      *>    2014-SR-13.18.33.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR1 (Data description entry). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1746 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
           50 ITEM PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY ITEM.
           STOP RUN.
