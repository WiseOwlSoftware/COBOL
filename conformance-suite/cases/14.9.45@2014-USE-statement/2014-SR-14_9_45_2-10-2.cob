      *>--- conformance-case
      *> id: 2014-SR-14_9_45_2-10-2
      *> rules: [2014-SR-14.9.45.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.45.2 SR10 (USE statement). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2378 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r21 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N10B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "r.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 20 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COL-A COLUMN 1 PIC 9 SOURCE IS WS-N.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE IS WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       B1 SECTION.
           USE BEFORE REPORTING DET-A.
       B1-P.
           TERMINATE R-1.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT
           INITIATE R-1
           GENERATE DET-A
           TERMINATE R-1
           CLOSE RPT
           DISPLAY "OK"
           STOP RUN.
