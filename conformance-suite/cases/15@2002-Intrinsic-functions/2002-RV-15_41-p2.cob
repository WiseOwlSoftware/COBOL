      *>--- conformance-case
      *> id: 2002-RV-15_41-p2
      *> rules: [2002-RV-15.41-p2, 2014-RV-15.48-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.41 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LOCALE-DATE("20020101") + 1.
           DISPLAY N.
           STOP RUN.
