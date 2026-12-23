      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-3
      *> rules: [2002-SR-14.8.37.2-3, 2014-SR-14.9.37.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR3 (START statement). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0862 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTNE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL RFILE ASSIGN TO "RFILE.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD RFILE.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT RFILE.
           MOVE 1 TO WS-KEY.
           START RFILE KEY IS NOT EQUAL TO WS-KEY.
           CLOSE RFILE.
           STOP RUN.
