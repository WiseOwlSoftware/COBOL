      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-27
      *> rules: [2002-GR-14.8.47.3-27, 2014-GR-14.9.47.3-28]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-18, 2002-B.3-24, 2002-B.3-28, 2014-A.3-28, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR27 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "SHRREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS KA
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
           SELECT FB ASSIGN TO "SHRREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS KB
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(10).
       FD  FB.
       01  RB PIC X(10).
       WORKING-STORAGE SECTION.
       01  KA PIC 9(8).
       01  KB PIC 9(8).
       01  K1 PIC 9(8).
       01  K2 PIC 9(8).
       01  K3 PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA
           MOVE "FIRST" TO RA
           WRITE RA
           CLOSE FA
           OPEN EXTEND FA
           OPEN EXTEND FB
           MOVE "A1" TO RA
           WRITE RA
           MOVE KA TO K1
           MOVE "B1" TO RB
           WRITE RB
           MOVE KB TO K2
           MOVE "A2" TO RA
           WRITE RA
           MOVE KA TO K3
           CLOSE FA FB
           IF K1 < K2 AND K2 < K3
               DISPLAY "ASCENDING"
           ELSE
               DISPLAY "NOT ASCENDING"
           END-IF
           STOP RUN.
