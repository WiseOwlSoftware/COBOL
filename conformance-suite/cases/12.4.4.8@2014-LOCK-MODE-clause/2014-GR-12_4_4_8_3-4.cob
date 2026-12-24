      *>--- conformance-case
      *> id: 2014-GR-12_4_4_8_3-4
      *> rules: [2014-GR-12.4.4.8.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.8.3 GR4 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D84.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-F ASSIGN TO "d84s.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT QA ASSIGN TO "d84s.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS STA.
           SELECT QB ASSIGN TO "d84s.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS STB.
           SELECT R-F ASSIGN TO "d84r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT RA ASSIGN TO "d84r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KA
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS STA.
           SELECT RB ASSIGN TO "d84r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KB
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS STB.
       DATA DIVISION.
       FILE SECTION.
       FD  S-F.
       01  S-R PIC X(4).
       FD  QA.
       01  QA-R PIC X(4).
       FD  QB.
       01  QB-R PIC X(4).
       FD  R-F.
       01  R-R PIC X(4).
       FD  RA.
       01  RA-R PIC X(4).
       FD  RB.
       01  RB-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST0 PIC XX.
       01  STA PIC XX.
       01  STB PIC XX.
       01  KA PIC 9(4).
       01  KB PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT S-F
           MOVE "S001" TO S-R  WRITE S-R
           MOVE "S002" TO S-R  WRITE S-R
           CLOSE S-F
           OPEN INPUT QA
           OPEN INPUT QB
           READ QA AT END CONTINUE END-READ
           DISPLAY "QA " STA
           READ QB AT END CONTINUE END-READ
           DISPLAY "QB " STB
           CLOSE QA
           CLOSE QB
           OPEN OUTPUT R-F
           MOVE "R001" TO R-R  WRITE R-R
           MOVE "R002" TO R-R  WRITE R-R
           CLOSE R-F
           OPEN INPUT RA
           OPEN INPUT RB
           READ RA NEXT RECORD AT END CONTINUE END-READ
           DISPLAY "RA " STA
           MOVE 1 TO KB
           READ RB INVALID KEY CONTINUE END-READ
           DISPLAY "RB " STB
           CLOSE RA
           CLOSE RB
           STOP RUN.
