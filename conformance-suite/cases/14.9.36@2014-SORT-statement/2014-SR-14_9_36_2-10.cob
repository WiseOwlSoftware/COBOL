      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-10
      *> rules: [2014-SR-14.9.36.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.2 SR10 (SORT statement). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR10A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT F1 ASSIGN TO "F1.DAT".
           SELECT F2 ASSIGN TO "F2.DAT".
       I-O-CONTROL.
           SAME SORT-MERGE AREA FOR SW F1.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SR USING F1 GIVING F2
           STOP RUN.
