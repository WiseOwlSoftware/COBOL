      *>--- conformance-case
      *> id: 2002-FMT-14_8_37_1
      *> rules: [2002-FMT-14.8.37.1, 2014-FMT-14.9.37.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-39]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.1: the START format: FIRST, LAST, KEY with a
      *> relational operator and WITH LENGTH, INVALID KEY and NOT
      *> INVALID KEY, and END-START. FIRST positions at the lowest
      *> key (§2002:14.8.37.3 GR18), LAST at the highest (GR19). KEY
      *> IS >= with LENGTH 1 compares one character: the first record
      *> whose key begins with B or more is BC, though the key item
      *> holds BI, which is greater than BC (GR17 b, c). A START
      *> whose KEY no record has takes the INVALID KEY phrase. The
      *> keys are letters of one run, which any collating sequence of
      *> the file keeps in order.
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
           MOVE "AB" TO REC-KEY
           MOVE "AAAA" TO REC-DATA
           WRITE IDX-REC
           MOVE "BC" TO REC-KEY
           MOVE "BBBB" TO REC-DATA
           WRITE IDX-REC
           MOVE "CD" TO REC-KEY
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
           DISPLAY "FIRST " REC-DATA
           MOVE "BI" TO REC-KEY
           START IDX-FILE KEY IS >= REC-KEY WITH LENGTH 1
               INVALID KEY DISPLAY "BAD"
               NOT INVALID KEY DISPLAY "OK"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY "LENGTH 1 " REC-DATA
           START IDX-FILE LAST
               INVALID KEY DISPLAY "NO LAST"
           END-START
           READ IDX-FILE PREVIOUS RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY "LAST " REC-DATA
           MOVE "BI" TO REC-KEY
           START IDX-FILE KEY = REC-KEY
               INVALID KEY DISPLAY "INVALID KEY"
               NOT INVALID KEY DISPLAY "FOUND"
           END-START
           CLOSE IDX-FILE
           STOP RUN.
