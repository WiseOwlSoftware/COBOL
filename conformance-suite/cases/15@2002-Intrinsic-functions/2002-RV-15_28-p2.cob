      *>--- conformance-case
      *> id: 2002-RV-15_28-p2
      *> rules: [2002-RV-15.28-p2, RV-15.6-T21.27, 2014-RV-15.30-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.28 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSTAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           COMPUTE WS-NUM = FUNCTION EXCEPTION-STATUS
           DISPLAY WS-NUM
           STOP RUN.
