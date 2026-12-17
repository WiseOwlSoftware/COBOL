      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-10
      *> rules: [2002-SR-14.8.24.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR10 (MOVE statement). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 FLD-X PIC X(3) VALUE "ABC".
       01 GRP-B.
          05 FLD-X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE CORRESPONDING GRP-A(1:3) TO GRP-B.
           DISPLAY FLD-X OF GRP-B.
           STOP RUN.
