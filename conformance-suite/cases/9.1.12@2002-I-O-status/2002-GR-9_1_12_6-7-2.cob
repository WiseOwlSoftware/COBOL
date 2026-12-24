      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-7-2
      *> rules: [2002-GR-9.1.12.6-7, 2014-GR-9.1.12.6-7]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR7 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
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
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FL.
       ERR-PARA.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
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
