      *>--- conformance-case
      *> id: 2002-FMT-14_8_37_1
      *> rules: [2002-FMT-14.8.37.1, 2014-FMT-14.9.37.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-25, 2014-A.3-33]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.1 (START statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "STRTIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IDX-FILE.
       01 IDX-REC.
           05 REC-KEY PIC X(2).
           05 REC-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "A1" TO REC-KEY
           MOVE "AAAA" TO REC-DATA
           WRITE IDX-REC
           MOVE "B2" TO REC-KEY
           MOVE "BBBB" TO REC-DATA
           WRITE IDX-REC
           MOVE "C3" TO REC-KEY
           MOVE "CCCC" TO REC-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           START IDX-FILE FIRST
               INVALID KEY DISPLAY "NO FIRST"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY REC-KEY
           MOVE "BX" TO REC-KEY
           START IDX-FILE KEY IS >= REC-KEY WITH LENGTH 1
               INVALID KEY DISPLAY "BAD"
               NOT INVALID KEY DISPLAY "OK"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY REC-KEY
           START IDX-FILE LAST
               INVALID KEY DISPLAY "NO LAST"
           END-START
           READ IDX-FILE PREVIOUS RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY REC-KEY
           CLOSE IDX-FILE
           STOP RUN.
