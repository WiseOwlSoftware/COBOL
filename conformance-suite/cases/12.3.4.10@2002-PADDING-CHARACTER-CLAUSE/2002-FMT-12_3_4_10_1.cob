      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_10_1
      *> rules: [2002-FMT-12.3.4.10.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.10.1 (PADDING CHARACTER clause). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL0312 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "PADFILE"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS.
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE.
       01  PREC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
