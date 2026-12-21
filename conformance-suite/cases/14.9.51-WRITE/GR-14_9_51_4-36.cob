      *>--- conformance-case
      *> id: GR-14_9_51_4-36
      *> rules: [GR-14.9.51.4-36]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.4 GR36 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXFILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXFILE.
       01  IDX-REC.
           05 REC-KEY  PIC X(4).
           05 REC-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXFILE
           MOVE "K001" TO REC-KEY
           MOVE "FIRST" TO REC-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "W1 INVALID"
               NOT INVALID KEY DISPLAY "W1 OK"
           END-WRITE
           DISPLAY "W1 STATUS " WS-STAT
           MOVE "K002" TO REC-KEY
           MOVE "SECOND" TO REC-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "W2 INVALID"
               NOT INVALID KEY DISPLAY "W2 OK"
           END-WRITE
           DISPLAY "W2 STATUS " WS-STAT
           MOVE "K001" TO REC-KEY
           MOVE "DUPLICATE" TO REC-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "W3 INVALID"
               NOT INVALID KEY DISPLAY "W3 OK"
           END-WRITE
           DISPLAY "W3 STATUS " WS-STAT
           CLOSE IDXFILE
           OPEN INPUT IDXFILE
           MOVE "K001" TO REC-KEY
           READ IDXFILE KEY IS REC-KEY
               INVALID KEY DISPLAY "R1 INVALID"
               NOT INVALID KEY DISPLAY "R1 " REC-DATA(1:5)
           END-READ
           CLOSE IDXFILE
           STOP RUN.
