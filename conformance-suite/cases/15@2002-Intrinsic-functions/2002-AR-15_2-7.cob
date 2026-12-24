      *>--- conformance-case
      *> id: 2002-AR-15_2-7
      *> rules: [2002-AR-15.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 AR7 (Intrinsic functions). A refusal: the rule
      *> forbids the second argument of LOCALE-DATE, a data item that
      *> no LOCALE clause defines, and WiseOwl refuses it at
      *> 2002 with COBOL1664 there; a compiler that accepts it fails.
      *> The program has no locale-name, so no name of the
      *> implementor's (§2002:12.2.6.3 GR5) can be what is refused.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC X(40).
       01 WS-L PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE("20240115" WS-L)
               TO WS-D
           DISPLAY WS-D
           STOP RUN.
