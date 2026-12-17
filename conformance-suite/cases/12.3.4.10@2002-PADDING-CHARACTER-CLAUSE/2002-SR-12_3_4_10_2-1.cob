      *>--- conformance-case
      *> id: 2002-SR-12_3_4_10_2-1
      *> rules: [2002-SR-12.3.4.10.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.10.2 SR1 (PADDING CHARACTER clause). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL6848 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADOUT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "AB".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
