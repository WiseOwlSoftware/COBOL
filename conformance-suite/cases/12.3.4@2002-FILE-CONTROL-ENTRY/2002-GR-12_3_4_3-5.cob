      *>--- conformance-case
      *> id: 2002-GR-12_3_4_3-5
      *> rules: [2002-GR-12.3.4.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.3 GR5 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR6:
      *> with no COLLATING SEQUENCE clause, alphanumeric record keys
      *> follow the native alphanumeric collating sequence; the READ
      *> NEXT order AAA, BBB, DDD reads that sequence; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(3).
           05 IDX-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "DDD" TO IDX-KEY
           MOVE "DELTA" TO IDX-DATA
           WRITE IDX-REC
           MOVE "AAA" TO IDX-KEY
           MOVE "ALPHA" TO IDX-DATA
           WRITE IDX-REC
           MOVE "BBB" TO IDX-KEY
           MOVE "BRAVO" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "BBB" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "BBB MISSING"
               NOT INVALID KEY DISPLAY IDX-KEY " " IDX-DATA
           END-READ
           MOVE "DDD" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "DDD MISSING"
               NOT INVALID KEY DISPLAY IDX-KEY " " IDX-DATA
           END-READ
           MOVE "AAA" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "AAA MISSING"
               NOT INVALID KEY DISPLAY IDX-KEY " " IDX-DATA
           END-READ
           MOVE "CCC" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "CCC MISSING"
               NOT INVALID KEY DISPLAY IDX-KEY " " IDX-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
