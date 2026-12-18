      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-10
      *> rules: [2002-GR-14.8.33.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR10 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWLOCK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS F1-KEY
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-S1.
           SELECT F2 ASSIGN TO "RWLOCK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS F2-KEY
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05 F1-KEY           PIC X(2).
           05 F1-DATA          PIC X(8).
       FD  F2.
       01  F2-REC.
           05 F2-KEY           PIC X(2).
           05 F2-DATA          PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-S1               PIC XX.
       01  WS-S2               PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F2-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       F2-ERR-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "01" TO F1-KEY
           MOVE "OLDVALUE" TO F1-DATA
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           OPEN I-O F2
           MOVE "01" TO F1-KEY
           READ F1
           DISPLAY "READ F1 " WS-S1
           MOVE "01" TO F2-KEY
           MOVE "NEWVALUE" TO F2-DATA
           REWRITE F2-REC
           DISPLAY "REWRITE F2 " WS-S2
           CLOSE F2 F1
           OPEN INPUT F1
           MOVE "01" TO F1-KEY
           READ F1
           DISPLAY "DATA " F1-DATA
           CLOSE F1
           STOP RUN.
