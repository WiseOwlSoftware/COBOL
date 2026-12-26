      *>--- conformance-case
      *> id: 2002-GR-9_1_7_3-p1
      *> rules: [2002-GR-9.1.7.3-p1, 2014-GR-9.1.7.3-p1,
      *>    2014-GR-9.1.7.3-p3, 2002-GR-9.1.7.3-p3, 2014-GR-14.9.9.3-3]
      *> accept: [2002, 2014]
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2002:9.1.7.3 p1 (Organization). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Each
      *> record may be stored, retrieved, or deleted by providing the
      *> value of a specified key; key order of READ NEXT after START
      *> depends on the collating sequence; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXORG01"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               ALTERNATE RECORD KEY IS IDX-ALT
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(3).
           05 IDX-ALT  PIC X(5).
           05 IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "003" TO IDX-KEY
           MOVE "CCCCC" TO IDX-ALT
           MOVE "DELTA" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAIL 003"
           END-WRITE
           MOVE "001" TO IDX-KEY
           MOVE "AAAAA" TO IDX-ALT
           MOVE "ALPHA" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAIL 001"
           END-WRITE
           MOVE "002" TO IDX-KEY
           MOVE "BBBBB" TO IDX-ALT
           MOVE "BRAVO" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAIL 002"
           END-WRITE
           CLOSE IDX-FILE
           OPEN I-O IDX-FILE
           MOVE "002" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "READ FAIL 002"
               NOT INVALID KEY DISPLAY "BY KEY 002: " IDX-DATA
           END-READ
           MOVE "CCCCC" TO IDX-ALT
           READ IDX-FILE KEY IS IDX-ALT
               INVALID KEY DISPLAY "READ FAIL CCCCC"
               NOT INVALID KEY
                   DISPLAY "BY ALT CCCCC: " IDX-KEY " " IDX-DATA
           END-READ
           MOVE "001" TO IDX-KEY
           DELETE IDX-FILE RECORD
               INVALID KEY DISPLAY "DELETE FAIL 001"
               NOT INVALID KEY DISPLAY "DELETED 001"
           END-DELETE
           MOVE "001" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "001 NOT FOUND"
               NOT INVALID KEY DISPLAY "001 STILL THERE"
           END-READ
           MOVE "BBBBB" TO IDX-ALT
           READ IDX-FILE KEY IS IDX-ALT
               INVALID KEY DISPLAY "READ FAIL BBBBB"
               NOT INVALID KEY
                   DISPLAY "BY ALT BBBBB: " IDX-KEY " " IDX-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
