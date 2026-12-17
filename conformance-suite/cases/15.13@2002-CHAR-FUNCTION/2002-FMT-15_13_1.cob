      *>--- conformance-case
      *> id: 2002-FMT-15_13_1
      *> rules: [2002-FMT-15.13.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.13.1 (CHAR function). A refusal: the rule forbids line
      *> 7 of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL1504 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR (66 67) TO WS-C.
           DISPLAY "DONE".
           STOP RUN.
