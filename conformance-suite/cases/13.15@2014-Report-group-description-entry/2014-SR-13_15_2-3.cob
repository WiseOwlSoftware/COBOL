      *>--- conformance-case
      *> id: 2014-SR-13_15_2-3
      *> rules: [2014-SR-13.15.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.15.2 SR3 (Report group description entry). A refusal:
      *> the rule forbids line 13 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1746 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r10 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS RP.
       REPORT SECTION.
       RD RP.
       01 DL TYPE DE.
          00 LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F
           INITIATE RP
           GENERATE DL
           TERMINATE RP
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
