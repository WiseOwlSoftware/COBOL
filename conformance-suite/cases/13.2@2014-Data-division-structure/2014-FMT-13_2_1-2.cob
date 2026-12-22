      *>--- conformance-case
      *> id: 2014-FMT-13_2_1-2
      *> rules: [2014-FMT-13.2.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.2.1 (Data division structure). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF038.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "rf1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 REPORT IS RPT.
       REPORT SECTION.
       01 C1 CONSTANT AS 4.
       RD RPT.
       01 D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(C1) VALUE "abcd".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
