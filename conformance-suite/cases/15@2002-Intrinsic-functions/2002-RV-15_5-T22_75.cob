      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_75
      *> rules: [2002-RV-15.5-T22.75]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 75 (Intrinsic functions). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL0844 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5).
       01 A PIC X(21).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION WHEN-COMPILED.
           STOP RUN.
