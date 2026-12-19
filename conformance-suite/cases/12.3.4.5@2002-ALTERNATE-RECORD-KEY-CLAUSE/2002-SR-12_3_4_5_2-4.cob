      *>--- conformance-case
      *> id: 2002-SR-12_3_4_5_2-4
      *> rules: [2002-SR-12.3.4.5.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.2 SR4 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: SR4 forbids only an alternate key sharing the prime
      *> key's leftmost byte; GR1: the clause 'specifies an alternate
      *> record key for the file'; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "ALTKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS REC-ALT
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 REC-KEY  PIC X(4).
           05 REC-ALT  PIC X(4).
           05 REC-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "0001" TO REC-KEY
           MOVE "BBBB" TO REC-ALT
           MOVE "ALPHA1" TO REC-DATA
           WRITE IDX-REC
           MOVE "0002" TO REC-KEY
           MOVE "AAAA" TO REC-ALT
           MOVE "BRAVO2" TO REC-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "AAAA" TO REC-ALT
           READ IDX-FILE KEY IS REC-ALT
               INVALID KEY DISPLAY "NOT FOUND"
           END-READ
           DISPLAY REC-DATA
           MOVE "BBBB" TO REC-ALT
           READ IDX-FILE KEY IS REC-ALT
               INVALID KEY DISPLAY "NOT FOUND"
           END-READ
           DISPLAY REC-DATA
           CLOSE IDX-FILE
           STOP RUN.
