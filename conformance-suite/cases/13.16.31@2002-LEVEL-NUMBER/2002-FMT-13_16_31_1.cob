      *>--- conformance-case
      *> id: 2002-FMT-13_16_31_1
      *> rules: [2002-FMT-13.16.31.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.1 (Level-number). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0001 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 FLD-A PIC X(3) VALUE "ABC".
          FLD-B PIC 9(2) VALUE 42.
       PROCEDURE DIVISION.
           DISPLAY FLD-A
           STOP RUN.
