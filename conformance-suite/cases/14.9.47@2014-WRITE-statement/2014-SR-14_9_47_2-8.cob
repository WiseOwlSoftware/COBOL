      *>--- conformance-case
      *> id: 2014-SR-14_9_47_2-8
      *> rules: [2014-SR-14.9.47.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.2 SR8 (WRITE statement). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7352 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFOBJ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d066sq.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(10).
       WORKING-STORAGE SECTION.
       01  OT TYPEDEF STRONG.
           05  OT-X PIC X(4).
           05  OT-O USAGE OBJECT REFERENCE.
       01  G TYPE OT.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F
           WRITE FILE F FROM G
           CLOSE F
           STOP RUN.
