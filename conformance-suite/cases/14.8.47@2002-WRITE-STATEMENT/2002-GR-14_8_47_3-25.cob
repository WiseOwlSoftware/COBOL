      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-25
      *> rules: [2002-GR-14.8.47.3-25]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-18]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR25 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR25a: output mode, first record released is 1; extend: one
      *> greater than highest existing; relative number moved into
      *> relative key; b) a matching record gives '22'; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "RELTST"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY1
               FILE STATUS IS WS-ST1.
           SELECT RND-FILE ASSIGN TO "RELTST"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY2
               FILE STATUS IS WS-ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       FD  RND-FILE.
       01  RND-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY1 PIC 9(4).
       01  WS-KEY2 PIC 9(4).
       01  WS-ST1  PIC XX.
       01  WS-ST2  PIC XX.
       01  WS-ED   PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE 9 TO WS-KEY1
           MOVE "REC-A" TO SEQ-REC
           WRITE SEQ-REC
           MOVE WS-KEY1 TO WS-ED
           DISPLAY WS-ED
           MOVE "REC-B" TO SEQ-REC
           WRITE SEQ-REC
           MOVE WS-KEY1 TO WS-ED
           DISPLAY WS-ED
           CLOSE SEQ-FILE
           OPEN EXTEND SEQ-FILE
           MOVE "REC-C" TO SEQ-REC
           WRITE SEQ-REC
           MOVE WS-KEY1 TO WS-ED
           DISPLAY WS-ED
           CLOSE SEQ-FILE
           OPEN I-O RND-FILE
           MOVE 2 TO WS-KEY2
           MOVE "REC-X" TO RND-REC
           WRITE RND-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "VALID"
           END-WRITE
           DISPLAY WS-ST2
           MOVE 5 TO WS-KEY2
           MOVE "REC-Y" TO RND-REC
           WRITE RND-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "VALID"
           END-WRITE
           DISPLAY WS-ST2
           CLOSE RND-FILE
           STOP RUN.
