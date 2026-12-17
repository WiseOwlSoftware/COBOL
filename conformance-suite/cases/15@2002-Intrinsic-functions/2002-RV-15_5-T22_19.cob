      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_19
      *> rules: [2002-RV-15.5-T22.19]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 19 (Intrinsic functions). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL0844 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(40) USAGE NATIONAL.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION EXCEPTION-FILE-N.
           STOP RUN.
