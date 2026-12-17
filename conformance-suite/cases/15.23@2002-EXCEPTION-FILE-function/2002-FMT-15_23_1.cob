      *>--- conformance-case
      *> id: 2002-FMT-15_23_1
      *> rules: [2002-FMT-15.23.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.23.1 (EXCEPTION-FILE function). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0900 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-FILE ("X") TO WS-X.
           DISPLAY "DONE".
           STOP RUN.
