      *>--- conformance-case
      *> id: 2002-FMT-15_27_1
      *> rules: [2002-FMT-15.27.1, 2014-RV-15.6-T22.23,
      *>    2014-FMT-15.29.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.27.1 (EXCEPTION-STATEMENT function). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1504 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXSTMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STMT PIC X(31).
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-STATEMENT (1) TO WS-STMT
           DISPLAY WS-STMT
           STOP RUN.
