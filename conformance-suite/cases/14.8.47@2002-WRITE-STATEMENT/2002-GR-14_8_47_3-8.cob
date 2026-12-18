      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-8
      *> rules: [2002-GR-14.8.47.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR8 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRLOCK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "WLOCKRF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY1
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS WS-S1.
           SELECT F2 ASSIGN TO "WLOCKRF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY2
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS WS-S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1             PIC X(10).
       FD  F2.
       01  R2             PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY1        PIC 9(4).
       01  WS-KEY2        PIC 9(4).
       01  WS-S1          PIC XX.
       01  WS-S2          PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F2-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       F2-ERR-PARA.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F1
           OPEN I-O SHARING WITH ALL OTHER F2
           MOVE 1 TO WS-KEY1
           MOVE "LOCKED-REC" TO R1
           WRITE R1 WITH LOCK
               INVALID KEY DISPLAY "WRITE INVALID"
           END-WRITE
           DISPLAY "WRITE " WS-S1
           MOVE 1 TO WS-KEY2
           READ F2
               INVALID KEY DISPLAY "READ INVALID"
           END-READ
           DISPLAY "READ2 " WS-S2
           UNLOCK F1 RECORDS
           READ F2
               INVALID KEY DISPLAY "READ INVALID"
           END-READ
           DISPLAY "READ2 " WS-S2
           CLOSE F2
           CLOSE F1
           STOP RUN.
