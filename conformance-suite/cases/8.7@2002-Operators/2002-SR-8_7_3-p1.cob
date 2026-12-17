      *>--- conformance-case
      *> id: 2002-SR-8_7_3-p1
      *> rules: [2002-SR-8.7.3-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.3 p1 (Operators). A refusal: the rule forbids line 4
      *> of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL2993 there; a compiler that accepts it fails. Placed from
      *> the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONCAT1.
000300 PROCEDURE DIVISION.
000400     DISPLAY "AB" &"CD".
000500     STOP RUN.
