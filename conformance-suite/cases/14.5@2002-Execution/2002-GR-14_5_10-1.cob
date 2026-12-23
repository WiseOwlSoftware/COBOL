      *>--- conformance-case
      *> id: 2002-GR-14_5_10-1
      *> rules: [2002-GR-14.5.10-1, 2014-GR-14.6.10-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.10 GR1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WEAK: 14.5.10 GR1: an
      *> implicit CLOSE is executed for each file in open mode and
      *> declaratives are not executed; the 2002 text puts this at run
      *> unit end, after the last DISPLAY; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "IMPLCLS.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC                 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT                 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       OUT-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUT-FILE.
       OUT-ERR-PARA.
           DISPLAY "DECLARATIVE EXECUTED " WS-STAT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           IF WS-STAT = "00"
               DISPLAY "OPEN OK"
           END-IF
           READ OUT-FILE
           MOVE "RECORD-ONE" TO OUT-REC
           WRITE OUT-REC
           IF WS-STAT = "00"
               DISPLAY "WRITE OK"
           END-IF
           DISPLAY "STOPPING WITH FILE OPEN"
           STOP RUN.
