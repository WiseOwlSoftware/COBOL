      *>--- conformance-case
      *> id: 2002-GR-9_1_13-p1-2
      *> rules: [2002-GR-9.1.13-p1, 2014-GR-9.1.13-p1,
      *>    2002-GR-9.1.12-p1, 2014-GR-9.1.12-p1, 2002-GR-9.1.12.4-3,
      *>    2014-GR-9.1.12.4-3]
      *> accept: [2002, 2014]
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:9.1.13 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IKALL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "IKALLR"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF
           MOVE 1 TO RK
           MOVE "ONE " TO RREC
           WRITE RREC
           CLOSE XF
           OPEN I-O XF
           MOVE 1 TO RK
           MOVE "DUP " TO RREC
           WRITE RREC
               INVALID KEY DISPLAY "WRITE INVALID " FS
               NOT INVALID KEY DISPLAY "WRITE OK"
           END-WRITE
           MOVE 5 TO RK
           MOVE "RW  " TO RREC
           REWRITE RREC
               INVALID KEY DISPLAY "REWRITE INVALID " FS
               NOT INVALID KEY DISPLAY "REWRITE OK"
           END-REWRITE
           MOVE 6 TO RK
           DELETE XF RECORD
               INVALID KEY DISPLAY "DELETE INVALID " FS
               NOT INVALID KEY DISPLAY "DELETE OK"
           END-DELETE
           MOVE 9 TO RK
           START XF KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "START INVALID " FS
               NOT INVALID KEY DISPLAY "START OK"
           END-START
           MOVE 9 TO RK
           READ XF
               INVALID KEY DISPLAY "READ INVALID " FS
               NOT INVALID KEY DISPLAY "READ OK"
           END-READ
           MOVE 1 TO RK
           READ XF
               INVALID KEY DISPLAY "READ1 INVALID"
               NOT INVALID KEY DISPLAY "REC1 " RREC
           END-READ
           MOVE 5 TO RK
           READ XF
               INVALID KEY DISPLAY "REC5 ABSENT"
               NOT INVALID KEY DISPLAY "REC5 " RREC
           END-READ
           MOVE 6 TO RK
           READ XF
               INVALID KEY DISPLAY "REC6 ABSENT"
               NOT INVALID KEY DISPLAY "REC6 " RREC
           END-READ
           CLOSE XF
           STOP RUN.
