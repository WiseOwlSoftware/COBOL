      *>--- conformance-case
      *> id: 2002-SR-13_16_51_2-2
      *> rules: [2002-SR-13.16.51.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.51.2 SR2 (SOURCE clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2770 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC A(3) VALUE "ABC".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 999 SOURCE WS-A.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
