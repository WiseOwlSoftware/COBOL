      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-8
      *> rules: [2014-SR-14.9.29.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.29.2 SR8 (READ statement). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0864 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S8CONTROL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01 WS-K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE 1 TO WS-K
           MOVE "ABCDEFG" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           MOVE 1 TO WS-K
           READ F KEY IS WS-K
           END-READ
           CLOSE F
           STOP RUN.
