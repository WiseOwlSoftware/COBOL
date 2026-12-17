      *>--- conformance-case
      *> id: 2002-GR-13_16_31_3-2
      *> rules: [2002-GR-13.16.31.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.3 GR2 (Level-number). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1747 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 FLD-A PIC X(3) VALUE "ABC".
          05 FLD-B PIC X(2) VALUE "DE".
       66 ALT-NAME PIC X(5).
       PROCEDURE DIVISION.
           DISPLAY ALT-NAME.
           STOP RUN.
