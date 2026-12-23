      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-12-2
      *> rules: [2014-SR-14.9.23.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.2 SR12 (MERGE statement). A refusal: the rule
      *> forbids line 26 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DVARIABLEGIVINGMINABO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT U1 ASSIGN TO "U1.dat".
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT G1 ASSIGN TO "G1.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW
           RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
       01 SW-REC.
          05 SW-K PIC XX.
          05 SW-X PIC X(4).
       FD U1.
       01 U1-REC PIC X(6).
       FD U2.
       01 U2-REC PIC X(4).
       FD G1
           RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01 G1-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY SW-K USING U1 U2 GIVING G1.
           STOP RUN.
