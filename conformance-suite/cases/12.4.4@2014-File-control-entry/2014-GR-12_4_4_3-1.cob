      *>--- conformance-case
      *> id: 2014-GR-12_4_4_3-1
      *> rules: [2014-GR-12.4.4.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.3 GR1 (File control entry). A refusal: the rule
      *> forbids line 30 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL6847 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "x.dat"
               ORGANIZATION INDEXED RECORD KEY XK.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XREC.
           05 XK PIC X(4).
           05 XA PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "P1".
           CALL "P2".
           STOP RUN.
       END PROGRAM P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "x.dat"
               ORGANIZATION INDEXED RECORD KEY XA.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XREC.
           05 XK PIC X(4).
           05 XA PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "P2".
           GOBACK.
       END PROGRAM P2.
