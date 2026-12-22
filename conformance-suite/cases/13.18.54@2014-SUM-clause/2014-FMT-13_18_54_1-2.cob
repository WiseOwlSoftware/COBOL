      *>--- conformance-case
      *> id: 2014-FMT-13_18_54_1-2
      *> rules: [2014-FMT-13.18.54.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.54.1 (SUM clause). A refusal: the rule forbids line
      *> 18 of the program below, and WiseOwl refuses it at 2014 with
      *> COBOL0001 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF068.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rfr.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1 REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       REPORT SECTION.
       RD RPT CONTROLS ARE FINAL N.
       01 D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9 SOURCE IS N.
       01 TYPE CONTROL FOOTING N LINE PLUS 1.
           05 COLUMN 1 PIC 99 SUM N ROUNDED RESET ON FINAL.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           INITIATE RPT
           GENERATE D1
           TERMINATE RPT
           CLOSE F1
           DISPLAY "OK"
           STOP RUN.
