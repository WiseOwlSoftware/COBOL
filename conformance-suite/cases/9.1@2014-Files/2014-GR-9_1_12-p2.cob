      *>--- conformance-case
      *> id: 2014-GR-9_1_12-p2
      *> rules: [2014-GR-9.1.12-p2]
      *> accept: [2014]
      *> requires: [2014-A.3-24]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.1.12 p2 (Files). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r30 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUCCNOUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "succx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               ALTERNATE RECORD KEY IS XA WITH DUPLICATES
               FILE STATUS IS ST.
           SELECT OPTIONAL O ASSIGN TO "succo.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
           SELECT S ASSIGN TO "succs.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
           SELECT V ASSIGN TO "succv.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
           SELECT R ASSIGN TO "succv.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  XR.
           05 XK PIC X(2).
           05 XA PIC X(2).
       FD  O.
       01  OR1 PIC X(4).
       FD  S.
       01  SR1 PIC X(4).
       FD  V RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS.
       01  VR PIC X(8).
       FD  R RECORD IS VARYING IN SIZE FROM 2 TO 4 CHARACTERS.
       01  RR PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-EC SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D-EC-P.
           DISPLAY "USE-EC " ST.
       D-F SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X O S V R.
       D-F-P.
           DISPLAY "USE-FILE " ST.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT X
           MOVE "01AA" TO XR
           WRITE XR
           MOVE "02AA" TO XR
           WRITE XR
           DISPLAY "W02 " ST
           CLOSE X
           OPEN INPUT X
           MOVE "AA" TO XA
           START X KEY IS = XA
           READ X NEXT
           DISPLAY "R02 " ST
           CLOSE X
           OPEN INPUT O
           DISPLAY "O05 " ST
           CLOSE O
           OPEN OUTPUT S
           DISPLAY "O00 " ST
           CLOSE S WITH NO REWIND
           DISPLAY "C07 " ST
           OPEN OUTPUT V
           MOVE "ABCDEFGH" TO VR
           WRITE VR
           CLOSE V
           OPEN INPUT R
           READ R
           DISPLAY "R04 " ST
           CLOSE R
           STOP RUN.
