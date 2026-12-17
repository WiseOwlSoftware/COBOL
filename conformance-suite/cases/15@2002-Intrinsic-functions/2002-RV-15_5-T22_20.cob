      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_20
      *> rules: [2002-RV-15.5-T22.20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 20 (Intrinsic functions). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL0844 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       01 A PIC X(80).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION EXCEPTION-LOCATION
           MOVE FUNCTION EXCEPTION-LOCATION TO A
           STOP RUN.
