      *>--- conformance-case
      *> id: 2002-SR-13_16_44_2-3
      *> rules: [2002-SR-13.16.44.2-3, 2014-SR-13.4.4.2-8,
      *>    2014-SR-13.18.46.2-3, 2014-SR-14.9.26.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.44.2 SR3 (REPORT clause). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2371 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTREF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  RPT-LINE TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN INPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
