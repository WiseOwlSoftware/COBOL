      *>--- conformance-case
      *> id: 2002-SR-12_3_4_5_2-3
      *> rules: [2002-SR-12.3.4.5.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.2 SR3 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Portability: START NOT LESS THAN "A " then READ
      *> NEXT ordering ALFA before ZETA reads the native collating
      *> sequence; no STANDARD-1 PROGRAM COLLATING SEQUENCE is named; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KF ASSIGN TO "ALTKF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS REC-ALT.
       DATA DIVISION.
       FILE SECTION.
       FD  KF.
       01  KF-REC.
           05 REC-KEY  PIC X(4).
           05 REC-ALT  PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT KF
           MOVE "0001" TO REC-KEY
           MOVE "ZETA" TO REC-ALT
           WRITE KF-REC
               INVALID KEY DISPLAY "WRITE1 FAILED"
           END-WRITE
           MOVE "0002" TO REC-KEY
           MOVE "ALFA" TO REC-ALT
           WRITE KF-REC
               INVALID KEY DISPLAY "WRITE2 FAILED"
           END-WRITE
           CLOSE KF
           OPEN INPUT KF
           MOVE "ALFA" TO REC-ALT
           READ KF KEY IS REC-ALT
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "ALFA KEY " REC-KEY
           END-READ
           MOVE "ZETA" TO REC-ALT
           READ KF KEY IS REC-ALT
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "ZETA KEY " REC-KEY
           END-READ
           MOVE "ZETA" TO REC-ALT
           START KF KEY IS EQUAL TO REC-ALT
               INVALID KEY DISPLAY "START FAILED"
           END-START
           READ KF NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY "NEXT " REC-KEY " " REC-ALT
           END-READ
           CLOSE KF
           STOP RUN.
