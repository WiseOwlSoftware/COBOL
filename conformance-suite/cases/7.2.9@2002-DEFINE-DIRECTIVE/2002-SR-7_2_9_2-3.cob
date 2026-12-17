      *>--- conformance-case
      *> id: 2002-SR-7_2_9_2-3
      *> rules: [2002-SR-7.2.9.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.9.2 SR3 (DEFINE directive). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1619 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTARITH.
       PROCEDURE DIVISION.
       >>DEFINE CTVAL AS 2 ** 3
       >>IF CTVAL = 8
           DISPLAY "EIGHT"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
           STOP RUN.
