      *>--- conformance-case
      *> id: 2002-SR-13_13_2-7
      *> rules: [2002-SR-13.13.2-7, 2014-SR-13.15.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR7 (Report group description entry). A refusal:
      *> the rule forbids line 18 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL5092 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DL.
           DISPLAY DL.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
