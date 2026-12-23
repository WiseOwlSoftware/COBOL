      *>--- conformance-case
      *> id: 2014-FMT-14_9_45_1-9
      *> rules: [2014-FMT-14.9.45.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.45.1 (USE statement). A refusal: the rule forbids
      *> line 22 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL5506 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r38 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.45.1 format 2 prints BEFORE and REPORTING, both
      *> underlined, so neither may be left out. The USE statement
      *> below leaves BEFORE out; DT is a report group, as SR9 asks, so
      *> nothing else is wrong. The control writes BEFORE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USERNB2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "s101-rep.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT 60 LINES.
       01  DT TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE REPORTING DT.
       D-PARA.
           DISPLAY "BEFORE DT".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRF.
           INITIATE RP.
           GENERATE DT.
           TERMINATE RP.
           CLOSE PRF.
           DISPLAY "OK".
           STOP RUN.
