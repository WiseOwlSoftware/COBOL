      *>--- conformance-case
      *> id: 2014-SR-14_9_47_2-3
      *> rules: [2014-SR-14.9.47.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.2 SR3 (WRITE statement). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1720 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKEYEOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "d066ix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-K.
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05  IX-K PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT IX
           WRITE IX-REC
               AT END-OF-PAGE DISPLAY "EOP"
           END-WRITE
           STOP RUN.
