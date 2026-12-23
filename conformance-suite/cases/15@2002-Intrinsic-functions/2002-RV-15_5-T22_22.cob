      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_22
      *> rules: [2002-RV-15.5-T22.22, 2014-RV-15.6-T22.23]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 22 (Intrinsic functions). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL0844 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSTMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 0.
       01 WS-A PIC X(31) VALUE SPACES.
       PROCEDURE DIVISION.
           COMPUTE WS-N = FUNCTION EXCEPTION-STATEMENT.
           STOP RUN.
