      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-2
      *> rules: [2014-SR-14.9.29.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.29.2 SR2 (READ statement). A refusal: the rule
      *> forbids line 24 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1533 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSTRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdstro.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R TYPE T2.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
          05 A1 PIC X(4).
       01 T2 TYPEDEF STRONG.
          05 A2 PIC X(4).
       01 W TYPE T1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCD" TO A2 OF R
           WRITE R
           CLOSE F
           OPEN INPUT F
           READ F INTO W AT END CONTINUE END-READ
           DISPLAY "W=" A1 OF W
           CLOSE F
           STOP RUN.
