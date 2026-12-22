      *>--- conformance-case
      *> id: 2014-SR-13_18_16_2-4
      *> rules: [2014-SR-13.18.16.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.16.2 SR4 (CONTROL clause). A refusal: the rule
      *> forbids line 15 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1699 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The length is an identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTROLREFMODLENGTHIDENTIFIE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ctlrm.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 CX PIC X(6) VALUE SPACES.
       01 WS-N PIC 9 VALUE 3.
       REPORT SECTION.
       RD R-1 CONTROL IS CX (1:WS-N).
       01 DT TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
