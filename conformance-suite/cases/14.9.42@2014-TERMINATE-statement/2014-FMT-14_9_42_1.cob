      *>--- conformance-case
      *> id: 2014-FMT-14_9_42_1
      *> rules: [2014-FMT-14.9.42.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.42.1 (TERMINATE statement). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL5506 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTFMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "rptfmt.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT 60 LINES.
       01  DT TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRF.
           INITIATE RP.
           GENERATE DT.
           TERMINATE.
           CLOSE PRF.
           DISPLAY "OK".
           STOP RUN.
