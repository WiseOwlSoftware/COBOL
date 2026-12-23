      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-8-2
      *> rules: [2014-SR-14.9.36.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.2 SR8 (SORT statement). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2577 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR8D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT SW2 ASSIGN TO "S2.TMP".
           SELECT U ASSIGN TO "U.DAT".
           SELECT RPF ASSIGN TO "R.RPT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(5).
       SD SW2.
       01 SR2 PIC X(5).
       FD U.
       01 UR PIC X(5).
       FD RPF REPORT IS RPT.
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SR USING U GIVING RPF
           STOP RUN.
