      *>--- conformance-case
      *> id: GR-14_9_41_4-13
      *> rules: [GR-14.9.41.4-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.4 GR13 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "STLENIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(5).
           05 IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "AAA01" TO IDX-KEY
           MOVE "REC-1" TO IDX-DATA
           WRITE IDX-REC
           MOVE "ABC01" TO IDX-KEY
           MOVE "REC-2" TO IDX-DATA
           WRITE IDX-REC
           MOVE "ABD01" TO IDX-KEY
           MOVE "REC-3" TO IDX-DATA
           WRITE IDX-REC
           MOVE "BBB01" TO IDX-KEY
           MOVE "REC-4" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "ABZZZ" TO IDX-KEY
           START IDX-FILE KEY IS NOT LESS THAN IDX-KEY
               WITH LENGTH WS-LEN + 1
               INVALID KEY DISPLAY "INVALID 1"
               NOT INVALID KEY DISPLAY "VALID 1"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF 1"
               NOT AT END DISPLAY IDX-KEY " " IDX-DATA
           END-READ
           MOVE "ABQQQ" TO IDX-KEY
           START IDX-FILE KEY IS EQUAL TO IDX-KEY
               WITH LENGTH 2
               INVALID KEY DISPLAY "INVALID 2"
               NOT INVALID KEY DISPLAY "VALID 2"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF 2"
               NOT AT END DISPLAY IDX-KEY " " IDX-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
