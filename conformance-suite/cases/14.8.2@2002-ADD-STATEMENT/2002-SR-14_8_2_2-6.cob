      *>--- conformance-case
      *> id: 2002-SR-14_8_2_2-6
      *> rules: [2002-SR-14.8.2.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR6 (ADD statement). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1757 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 FLD-X PIC 9(3) VALUE 5.
       01 GRP-B.
          05 FLD-X PIC 9(3) VALUE 10.
       01 ELEM-C PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
           ADD CORRESPONDING ELEM-C TO GRP-B.
           DISPLAY FLD-X OF GRP-B.
           STOP RUN.
