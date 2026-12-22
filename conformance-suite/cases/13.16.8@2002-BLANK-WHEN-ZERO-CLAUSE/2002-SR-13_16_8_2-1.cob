      *>--- conformance-case
      *> id: 2002-SR-13_16_8_2-1
      *> rules: [2002-SR-13.16.8.2-1, 2014-SR-13.18.8.2-1,
      *>    2014-SR-13.18.40.2-19]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.8.2 SR1 (BLANK WHEN ZERO clause). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1934 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC S9(4) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           MOVE 5 TO WS-NUM.
           DISPLAY "DONE".
           STOP RUN.
