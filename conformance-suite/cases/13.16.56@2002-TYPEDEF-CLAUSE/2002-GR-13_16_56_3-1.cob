      *>--- conformance-case
      *> id: 2002-GR-13_16_56_3-1
      *> rules: [2002-GR-13.16.56.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.56.3 GR1 (TYPEDEF clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-REC TYPEDEF.
          05 FLD PIC X(3).
       PROCEDURE DIVISION.
           MOVE "ABC" TO FLD.
           STOP RUN.
