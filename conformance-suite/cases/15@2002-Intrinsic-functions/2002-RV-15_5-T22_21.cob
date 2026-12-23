      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_21
      *> rules: [2002-RV-15.5-T22.21, 2014-RV-15.6-T22.22,
      *>    2014-FMT-15.28.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 21 (Intrinsic functions). A refusal:
      *> the rule forbids line 7 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1504 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-LOCATION-N (1) TO W
           STOP RUN.
