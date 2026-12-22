      *>--- conformance-case
      *> id: 2014-SR-13_18_17_2-2
      *> rules: [2014-SR-13.18.17.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.17.2 SR2 (DEFAULT clause). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DFSR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(2) VALUE "AB".
       01 WS-N PIC 9(2) VALUE 12.
       01 SUBJ PIC 9(2) DEFAULT WS-A.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
