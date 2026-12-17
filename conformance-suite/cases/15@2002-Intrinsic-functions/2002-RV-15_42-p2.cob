      *>--- conformance-case
      *> id: 2002-RV-15_42-p2
      *> rules: [2002-RV-15.42-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.42 p2 (Intrinsic functions). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0844 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T42.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(21).
       01 A PIC X(30).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LOCALE-DATE("20020101")
           STOP RUN.
