      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-9-2
      *> rules: [2014-SR-14.9.36.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.2 SR9 (SORT statement). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR9B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT U ASSIGN TO "U.DAT".
           SELECT F ASSIGN TO "F.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC XX.
       FD U.
       01 UR PIC X(4).
       FD F.
       01 FR.
          05 IK PIC XX.
          05 IV PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SV SK USING U GIVING F
           STOP RUN.
