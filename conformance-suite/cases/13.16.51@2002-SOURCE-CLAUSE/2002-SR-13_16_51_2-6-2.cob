      *>--- conformance-case
      *> id: 2002-SR-13_16_51_2-6-2
      *> rules: [2002-SR-13.16.51.2-6, 2014-GR-13.15.3-3,
      *>    2014-SR-13.18.53.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.51.2 SR6 (SOURCE clause). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2013 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * §2002:13.16.51.2 SR6: with more than one SOURCE operand "the
      * entry shall be a repeating entry or shall be subordinate to a
      * repeating entry". The entry has one COLUMN and no OCCURS
      * (§2002:13.15 repetitions = 1) and two operands: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR6N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SR6N.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(2) VALUE "AA".
       01  W-B PIC X(2) VALUE "BB".
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(2) SOURCES ARE W-A W-B.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
