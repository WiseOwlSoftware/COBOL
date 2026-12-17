      *>--- conformance-case
      *> id: 2002-SR-13_16_43_2-4
      *> rules: [2002-SR-13.16.43.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.43.2 SR4 (RENAMES clause). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2740 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENSAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-1.
          05 FLD-A PIC X(2) VALUE "AB".
          05 FLD-B PIC X(2) VALUE "CD".
       66 REN-1 RENAMES FLD-A THRU FLD-A.
       PROCEDURE DIVISION.
           DISPLAY REN-1.
           STOP RUN.
