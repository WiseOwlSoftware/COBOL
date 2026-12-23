      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-12
      *> rules: [2014-SR-14.9.36.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.2 SR12 (SORT statement). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR12A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT X ASSIGN TO "X.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS XK.
           SELECT G ASSIGN TO "G.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(4).
       FD X.
       01 XR.
          05 XK PIC XX.
          05 XV PIC XX.
       FD G.
       01 GR PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SR USING X GIVING G
           STOP RUN.
