      *>--- conformance-case
      *> id: 2002-SR-12_3_4_12_2-3
      *> rules: [2002-SR-12.3.4.12.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.12.2 SR3 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: the test must never DISPLAY an unedited
      *> numeric item. DISPLAY IDX-CNT shows a PIC 9 item whose device
      *> form 14.9.11.4 GR1 leaves to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKFIXED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "RKFIXIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-CNT  PIC 9.
           05 IDX-TAB OCCURS 1 TO 5 TIMES DEPENDING ON IDX-CNT.
              10 IDX-ELT PIC X(2).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-CNT-ED PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "AAAA" TO IDX-KEY
           MOVE 2 TO IDX-CNT
           MOVE "XY" TO IDX-ELT(1)
           MOVE "ZW" TO IDX-ELT(2)
           WRITE IDX-REC
               INVALID KEY DISPLAY "WRITE1 FAILED"
           END-WRITE
           MOVE "BBBB" TO IDX-KEY
           MOVE 3 TO IDX-CNT
           MOVE "PQ" TO IDX-ELT(1)
           MOVE "RS" TO IDX-ELT(2)
           MOVE "TU" TO IDX-ELT(3)
           WRITE IDX-REC
               INVALID KEY DISPLAY "WRITE2 FAILED"
           END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "BBBB" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "NOTFOUND"
               NOT INVALID KEY
                   MOVE IDX-CNT TO WS-CNT-ED
                   DISPLAY IDX-KEY " " WS-CNT-ED " " IDX-ELT(1)
           END-READ
           MOVE "AAAA" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "NOTFOUND"
               NOT INVALID KEY
                   MOVE IDX-CNT TO WS-CNT-ED
                   DISPLAY IDX-KEY " " WS-CNT-ED " " IDX-ELT(1)
           END-READ
           MOVE "CCCC" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "NOTFOUND"
               NOT INVALID KEY
                   MOVE IDX-CNT TO WS-CNT-ED
                   DISPLAY IDX-KEY " " WS-CNT-ED " " IDX-ELT(1)
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
