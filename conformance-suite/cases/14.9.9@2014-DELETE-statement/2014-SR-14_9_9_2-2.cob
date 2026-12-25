      *>--- conformance-case
      *> id: 2014-SR-14_9_9_2-2
      *> rules: [2002-SR-14.8.9.2-2, 2014-SR-14.9.9.2-2,
      *>    SR-14.9.10.3-2, 1985-SR-IX.4.3.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-14_9_9_2-2-ok
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2014:14.9.9.2 SR2 (DELETE statement). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1720 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r16 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S50D2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s50d2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "AAAA" TO REC
           WRITE REC INVALID KEY CONTINUE END-WRITE
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
<<         DELETE F RECORD NOT INVALID KEY CONTINUE END-DELETE
           DISPLAY "DONE"
           STOP RUN.
