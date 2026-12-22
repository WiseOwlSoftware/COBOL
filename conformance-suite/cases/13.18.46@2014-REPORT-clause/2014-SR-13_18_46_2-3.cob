      *>--- conformance-case
      *> id: 2014-SR-13_18_46_2-3
      *> rules: [2014-SR-13.18.46.2-3, 2014-SR-14.9.26.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.46.2 SR3 (REPORT clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2371 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R3OPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "r.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O RPF.
           DISPLAY "RAN".
           STOP RUN.
