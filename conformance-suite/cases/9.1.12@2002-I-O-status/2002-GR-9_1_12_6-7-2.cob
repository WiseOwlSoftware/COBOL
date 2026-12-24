      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-7-2
      *> rules: [2002-GR-9.1.12.6-7, 2014-GR-9.1.12.6-7]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2014-A.3-26]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR7 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS47S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FL ASSIGN TO "IOS47S.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FL.
       01  FL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO RK
           START FL KEY IS EQUAL TO RK
           DISPLAY "START-CLOSED " ST
           OPEN OUTPUT FL
           MOVE "AAAAA" TO FL-REC
           WRITE FL-REC
           START FL KEY IS EQUAL TO RK
           DISPLAY "START-OUTPUT " ST
           READ FL NEXT
           DISPLAY "READ-OUTPUT " ST
           CLOSE FL
           OPEN INPUT FL
           START FL KEY IS EQUAL TO RK
           DISPLAY "START-INPUT " ST
           CLOSE FL
           OPEN I-O FL
           START FL KEY IS EQUAL TO RK
           DISPLAY "START-IO " ST
           CLOSE FL
           STOP RUN.
