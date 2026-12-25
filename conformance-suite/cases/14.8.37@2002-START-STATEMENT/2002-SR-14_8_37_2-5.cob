      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-5
      *> rules: [2002-SR-14.8.37.2-5, 2014-SR-14.9.37.2-5,
      *>    SR-14.9.41.3-5, 1985-SR-VIII.4.7.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-14_8_37_2-5-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.2 SR5 (START statement). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0862 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REL-KEY PIC 9(4).
       01  WS-OTHER-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT REL-FILE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 1 TO WS-REL-KEY
<<         START REL-FILE KEY IS = WS-OTHER-KEY
               INVALID KEY DISPLAY "INVALID"
           END-START
           CLOSE REL-FILE
           DISPLAY "DONE"
           STOP RUN.
