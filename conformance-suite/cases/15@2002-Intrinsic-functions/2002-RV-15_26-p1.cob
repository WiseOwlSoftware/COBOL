      *>--- conformance-case
      *> id: 2002-RV-15_26-p1
      *> rules: [2002-RV-15.26-p1, RV-15.6-T21.25, 2014-RV-15.28-p1,
      *>    2014-RV-15.6-T22.22, 2014-RV-15.28-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.26 p1 (Intrinsic functions). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ELOCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(40).
       01 WS-N PIC N(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO WS-X
           STOP RUN.
