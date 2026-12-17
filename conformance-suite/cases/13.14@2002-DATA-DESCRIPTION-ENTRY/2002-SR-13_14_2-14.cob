      *>--- conformance-case
      *> id: 2002-SR-13_14_2-14
      *> rules: [2002-SR-13.14.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR14 (Data description entry). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1529 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ITEM-T TYPEDEF PIC X(5).
          05 FLD PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY FLD.
           STOP RUN.
