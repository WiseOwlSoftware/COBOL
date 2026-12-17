      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-1
      *> rules: [2002-GR-13.16.58.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR1 (USAGE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USAGEGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP USAGE BINARY.
          05 A PIC X(4).
          05 B PIC 9(4).
       PROCEDURE DIVISION.
           MOVE 12 TO B
           DISPLAY B
           STOP RUN.
