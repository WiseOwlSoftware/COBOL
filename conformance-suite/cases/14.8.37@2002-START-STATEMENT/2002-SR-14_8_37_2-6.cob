      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-6
      *> rules: [2002-SR-14.8.37.2-6, 2014-SR-14.9.37.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR6 (START statement). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0862 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05  IKEY   PIC X(5).
           05  IDATA  PIC X(5).
       PROCEDURE DIVISION.
           OPEN OUTPUT IFILE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "A" TO IKEY
           START IFILE KEY IS NOT LESS THAN IDATA
               INVALID KEY DISPLAY "INVALID"
           END-START
           CLOSE IFILE
           STOP RUN.
