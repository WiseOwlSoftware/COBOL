      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-8
      *> rules: [2002-SR-14.8.37.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR8 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "STLENIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 REC-KEY  PIC X(5).
           05 REC-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "ABC01" TO REC-KEY
           MOVE "FIRST" TO REC-DATA
           WRITE IDX-REC
           MOVE "ABC02" TO REC-KEY
           MOVE "SECOND" TO REC-DATA
           WRITE IDX-REC
           MOVE "ABD01" TO REC-KEY
           MOVE "THIRD" TO REC-DATA
           WRITE IDX-REC
           MOVE "XYZ01" TO REC-KEY
           MOVE "FOURTH" TO REC-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "ABD99" TO REC-KEY
           START IDX-FILE KEY IS EQUAL TO REC-KEY
               WITH LENGTH WS-LEN
               INVALID KEY
                   DISPLAY "START INVALID"
               NOT INVALID KEY
                   DISPLAY "START OK"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END
                   DISPLAY "AT END"
               NOT AT END
                   DISPLAY REC-KEY " " REC-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
