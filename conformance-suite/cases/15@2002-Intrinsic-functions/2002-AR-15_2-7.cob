      *>--- conformance-case
      *> id: 2002-AR-15_2-7
      *> rules: [2002-AR-15.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 AR7 (Intrinsic functions). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1664 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOC IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(40).
       01 WS-L PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE("20240115" WS-L)
               TO WS-D
           DISPLAY WS-D
           STOP RUN.
