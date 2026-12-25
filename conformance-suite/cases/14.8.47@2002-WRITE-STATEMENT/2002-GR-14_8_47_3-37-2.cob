      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-37-2
      *> rules: [2002-GR-14.8.47.3-37]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR37 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR37a: key 'not greater than' the last key written gives '21'.
      *> Whether '1' < '2' rests on the file's collating sequence, and
      *> the test names none, so native order decides; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The second WRITE of key 3: a key equal to the last one is "not
      *> greater than" it (a), and equal to a key in the file (b), so
      *> the I-O status is 21 or 22 and the invalid key condition
      *> exists. Fails if only a lower key is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTINV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "WRTINV.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IDX-KEY
               COLLATING SEQUENCE IS STD1
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X.
           05 IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "2" TO IDX-KEY
           MOVE "TWO" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "INVALID 2 " WS-STAT
               NOT INVALID KEY DISPLAY "OK 2 " WS-STAT
           END-WRITE
           MOVE "1" TO IDX-KEY
           MOVE "ONE" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "INVALID 1 " WS-STAT
               NOT INVALID KEY DISPLAY "OK 1 " WS-STAT
           END-WRITE
           MOVE "3" TO IDX-KEY
           MOVE "THREE" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "INVALID 3 " WS-STAT
               NOT INVALID KEY DISPLAY "OK 3 " WS-STAT
           END-WRITE
           MOVE "3" TO IDX-KEY
           MOVE "AGAIN" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY
                   IF WS-STAT = "21" OR "22"
                       DISPLAY "INVALID 3 AGAIN"
                   ELSE
                       DISPLAY "WRONG STATUS " WS-STAT
                   END-IF
               NOT INVALID KEY DISPLAY "OK 3 AGAIN " WS-STAT
           END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IDX-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "READ " IDX-REC
               END-READ
           END-PERFORM
           CLOSE IDX-FILE
           STOP RUN.
