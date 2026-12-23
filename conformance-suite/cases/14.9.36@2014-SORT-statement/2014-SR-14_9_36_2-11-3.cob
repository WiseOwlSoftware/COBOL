      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-11-3
      *> rules: [2014-SR-14.9.36.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.2 SR11 (SORT statement). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT U ASSIGN TO "U.DAT".
           SELECT G ASSIGN TO "G.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01 SR.
          05 SK PIC XX.
          05 SX PIC X(4).
       FD U.
       01 UR PIC X(5).
       FD G RECORD IS VARYING IN SIZE FROM 3 TO 8.
       01 GR PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SK USING U GIVING G
           STOP RUN.
