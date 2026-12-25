      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-13
      *> rules: [2014-SR-14.9.23.2-13, 2002-SR-14.8.23.2-13,
      *>    SR-14.9.24.3-13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_23_2-13-control
      *>---
      *> §2014:14.9.23.2 SR13 (MERGE statement). A refusal: the rule
      *> forbids line 29 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT U1 ASSIGN TO "U1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT G1 ASSIGN TO "G1.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-REC.
          05 SW-K PIC XX.
          05 SW-X PIC X(2).
       FD U1.
       01 U1-REC PIC X(4).
       FD U2.
       01 U2-REC PIC X(4).
       FD G1.
       01 G1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
<<         MERGE SW ASCENDING KEY SW-K USING U1 U2 GIVING G1.
           STOP RUN.
