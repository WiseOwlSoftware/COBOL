      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-9
      *> rules: [2002-GR-14.8.29.3-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR9 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDCONF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "CONFL.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS STA.
           SELECT FB ASSIGN TO "CONFL.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS STB.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(4).
       FD  FB.
       01  RB PIC X(4).
       WORKING-STORAGE SECTION.
       01  STA PIC XX.
       01  STB PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FB-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FB.
       FB-ERR-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "REC1" TO RA
           WRITE RA
           MOVE "REC2" TO RA
           WRITE RA
           CLOSE FA
           OPEN I-O FA
           OPEN I-O FB
           READ FA
           READ FB
           DISPLAY "FB STATUS " STB
           CLOSE FA
           READ FB
           DISPLAY RB
           CLOSE FB
           STOP RUN.
