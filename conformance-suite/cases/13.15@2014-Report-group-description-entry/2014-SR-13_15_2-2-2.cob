      *>--- conformance-case
      *> id: 2014-SR-13_15_2-2-2
      *> rules: [2014-SR-13.15.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.15.2 SR2 (Report group description entry). A refusal:
      *> the rule forbids line 14 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL0307 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r10 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RP.
       REPORT SECTION.
       RD RP CONTROL IS FINAL.
       01 DL TYPE DE.
           02 LINE PLUS 1.
               03 COLUMN 1 FILLER PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPF
           INITIATE RP
           GENERATE RP
           TERMINATE RP
           CLOSE RPF
           DISPLAY "OK"
           STOP RUN.
