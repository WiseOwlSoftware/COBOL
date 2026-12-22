      *>--- conformance-case
      *> id: 2002-SR-13_13_2-14
      *> rules: [2002-SR-13.13.2-14, 2014-SR-13.15.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR14 (Report group description entry). A refusal:
      *> the rule forbids line 14 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL2247 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWPIC.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
