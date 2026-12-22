      *>--- conformance-case
      *> id: 2014-SR-13_18_33_2-4
      *> rules: [2014-SR-13.18.33.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.33.2 SR4 (Level-number). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1746 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L4RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "l4r.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DE1 TYPE DE LINE PLUS 1.
       77  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           STOP RUN.
