      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-9-3
      *> rules: [2014-SR-14.9.23.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.2 SR9 (MERGE statement). A refusal: the rule
      *> forbids line 27 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2577 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRPTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT RPF ASSIGN TO "RPF.dat".
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT G1 ASSIGN TO "G1.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-REC.
          05 SW-K PIC XX.
          05 SW-X PIC X(2).
       FD RPF REPORT IS RPT.
       FD U2.
       01 U2-REC PIC X(4).
       FD G1.
       01 G1-REC PIC X(4).
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY SW-K USING RPF U2 GIVING G1.
           STOP RUN.
