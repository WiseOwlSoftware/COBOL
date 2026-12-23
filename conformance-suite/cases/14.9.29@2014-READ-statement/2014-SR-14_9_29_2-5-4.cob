      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-5-4
      *> rules: [2014-SR-14.9.29.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.29.2 SR5 (READ statement). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1720 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S5CONTRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS F-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
           05 F-KEY PIC X(3).
           05 F-VAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "K01" TO F-KEY
           MOVE "ABCD" TO F-VAL
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           MOVE "K01" TO F-KEY
           READ F NOT AT END CONTINUE
           END-READ
           CLOSE F
           STOP RUN.
