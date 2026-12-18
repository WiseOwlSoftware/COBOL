      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p5
      *> rules: [2002-GR-9.1.14-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p5 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "SHRDATA"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS STA.
           SELECT FB ASSIGN TO "SHRDATA"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS STB.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(5).
       FD  FB.
       01  RB PIC X(5).
       WORKING-STORAGE SECTION.
       01  STA PIC XX.
       01  STB PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FA
           MOVE "HELLO" TO RA
           WRITE RA
           CLOSE FA
           OPEN INPUT FA
           DISPLAY "A " STA
           OPEN INPUT FB
           DISPLAY "B " STB
           READ FB
           DISPLAY "R " RB
           CLOSE FB
           CLOSE FA
           STOP RUN.
