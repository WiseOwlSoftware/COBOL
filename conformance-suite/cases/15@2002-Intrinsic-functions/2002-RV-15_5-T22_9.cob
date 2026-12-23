      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_9
      *> rules: [2002-RV-15.5-T22.9, RV-15.6-T21.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 9 (Intrinsic functions). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR-NATIONAL("A") TO N1
           DISPLAY N1
           STOP RUN.
