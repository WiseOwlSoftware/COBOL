      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-11-2
      *> rules: [2014-SR-14.9.23.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.2 SR11 (MERGE statement). A refusal: the rule
      *> forbids line 34 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D20.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT S2 ASSIGN TO "S2.dat".
           SELECT U1 ASSIGN TO "U1.dat".
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT G1 ASSIGN TO "G1.dat".
           SELECT G2 ASSIGN TO "G2.dat".
       I-O-CONTROL.
           SAME SORT-MERGE AREA FOR SW U2.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-REC.
          05 SW-K PIC XX.
          05 SW-X PIC X(2).
       SD S2.
       01 S2-REC.
          05 S2-K PIC XX.
          05 S2-X PIC X(2).
       FD U1.
       01 U1-REC PIC X(4).
       FD U2.
       01 U2-REC PIC X(4).
       FD G1.
       01 G1-REC PIC X(4).
       FD G2.
       01 G2-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY SW-K USING U1 U2 GIVING G1.
           STOP RUN.
