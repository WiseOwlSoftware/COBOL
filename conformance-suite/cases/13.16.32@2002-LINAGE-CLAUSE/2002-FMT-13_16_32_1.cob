      *>--- conformance-case
      *> id: 2002-FMT-13_16_32_1
      *> rules: [2002-FMT-13.16.32.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.32.1 (LINAGE clause). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL1970 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRINT-FILE ASSIGN TO "PRTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRINT-FILE
           LINAGE IS 10 LINES WITH FOOTING AT 8
           LINES AT BOTTOM 2 LINES AT TOP 2.
       01  PRINT-REC PIC X(20).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
