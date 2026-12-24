      *>--- conformance-case
      *> id: 2014-GR-14_9_33_3-7
      *> rules: [2014-GR-14.9.33.3-7]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.3-29, 2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.3 GR7 (REWRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWG7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT K ASSIGN TO "rwg7.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD K.
       01 KD PIC X DYNAMIC LENGTH LIMIT 20.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT K
           MOVE "ABCDE" TO KD
           WRITE KD INVALID KEY CONTINUE END-WRITE
           CLOSE K
           OPEN I-O K
           REWRITE KD FROM SPACE
               INVALID KEY CONTINUE
           END-REWRITE
           DISPLAY "RW " FS
           MOVE "QQQQQQ" TO KD
           READ K INVALID KEY CONTINUE END-READ
           IF FUNCTION LENGTH(KD) = 1
               DISPLAY "ONE"
           ELSE
               DISPLAY "NOT ONE"
           END-IF
           DISPLAY "[" KD "]"
           CLOSE K
           STOP RUN.
