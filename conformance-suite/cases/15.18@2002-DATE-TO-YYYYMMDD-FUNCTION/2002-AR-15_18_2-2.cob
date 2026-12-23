      *>--- conformance-case
      *> id: 2002-AR-15_18_2-2
      *> rules: [2002-AR-15.18.2-2, 2014-AR-15.20.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18.2 AR2 (DATE-TO-YYYYMMDD function). A refusal: the
      *> rule forbids line 4 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1627 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION DATE-TO-YYYYMMDD(991231 50.5)
           STOP RUN.
