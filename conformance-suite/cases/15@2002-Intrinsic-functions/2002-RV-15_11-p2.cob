      *>--- conformance-case
      *> id: 2002-RV-15_11-p2
      *> rules: [2002-RV-15.11-p2, 2014-RV-15.12-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.11 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1511 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       01 B PIC 1(4) VALUE B"0000".
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION BOOLEAN-OF-INTEGER (5 4)
           DISPLAY B
           STOP RUN.
