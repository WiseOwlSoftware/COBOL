      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-5
      *> rules: [2002-SR-12.3.4.6.2-5, 2014-SR-12.4.4.6.2-5,
      *>    SR-12.4.5.7.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-12_3_4_6_2-5-control
      *> requires: [A.3-40, A.3-41]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.6.2 SR5 (COLLATING SEQUENCE clause). A refusal:
      *> the rule forbids line 16 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1582 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2002
      *> pilot by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5NEG.
      *> §2002:12.3.4.6.2 SR5: record-key-name-1 shall be a
      *> record-key-name of THIS file control entry. GK is G's key,
      *> not F's: the key-level clause on F must be refused.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SR5NEGF.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK SOURCE IS F1 F2
<<             COLLATING SEQUENCE OF GK IS REV.
           SELECT G ASSIGN TO "SR5NEGG.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS GK SOURCE IS G1 G2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR.
          05 F1 PIC X.
          05 F2 PIC X.
       FD G.
       01 GR.
          05 G1 PIC X.
          05 G2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
