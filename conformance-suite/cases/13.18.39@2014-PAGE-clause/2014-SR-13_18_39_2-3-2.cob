      *>--- conformance-case
      *> id: 2014-SR-13_18_39_2-3-2
      *> rules: [2014-SR-13.18.39.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.39.2 SR3 (PAGE clause). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2709 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PG23B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PG23B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE 80 COLUMNS LAST CONTROL HEADING 2.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
