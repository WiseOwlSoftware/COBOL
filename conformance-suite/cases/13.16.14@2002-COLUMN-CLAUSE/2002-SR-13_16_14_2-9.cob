      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-9
      *> rules: [2002-SR-13.16.14.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.2 SR9 (COLUMN clause). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2711 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLRULE.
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
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
           05  COLUMN RIGHT PLUS 2 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
