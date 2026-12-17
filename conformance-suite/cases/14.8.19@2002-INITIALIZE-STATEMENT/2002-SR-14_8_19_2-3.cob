      *>--- conformance-case
      *> id: 2002-SR-14_8_19_2-3
      *> rules: [2002-SR-14.8.19.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.2 SR3 (INITIALIZE statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2031 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A-FLD PIC X(4).
          05 N-FLD PIC 9(3).
       PROCEDURE DIVISION.
           INITIALIZE GRP REPLACING ALPHANUMERIC DATA BY 1.5.
           DISPLAY A-FLD.
           STOP RUN.
