      *>--- conformance-case
      *> id: 2002-FMT-15_25_1
      *> rules: [2002-FMT-15.25.1, 2014-RV-15.6-T22.21,
      *>    2014-FMT-15.27.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.25.1 (EXCEPTION-LOCATION function). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1504 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-LOCATION (1) TO X
           STOP RUN.
