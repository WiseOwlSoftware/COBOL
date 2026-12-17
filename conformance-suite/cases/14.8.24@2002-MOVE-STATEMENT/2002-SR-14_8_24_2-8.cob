      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-8
      *> rules: [2002-SR-14.8.24.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR8 (MOVE statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0819 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVBIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 USAGE BINARY-LONG VALUE 5.
       01 X1 PIC X(10).
       01 N1 PIC 9(10).
       PROCEDURE DIVISION.
           MOVE B1 TO X1.
           STOP RUN.
