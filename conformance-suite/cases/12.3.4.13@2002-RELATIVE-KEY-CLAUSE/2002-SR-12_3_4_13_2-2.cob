      *>--- conformance-case
      *> id: 2002-SR-12_3_4_13_2-2
      *> rules: [2002-SR-12.3.4.13.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.13.2 SR2 (RELATIVE KEY clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR2:
      *> data-name-1 shall reference an unsigned integer data item
      *> without 'P'. WS-KEY PIC 9(4) is permitted, but DISPLAY WS-KEY
      *> shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELKEY01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELKEY01"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC         PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY          PIC 9(4) VALUE 0.
       01  WS-KEY-ED       PIC Z(3)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "ALPHA" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 1 FAILED"
           END-WRITE
           MOVE 2 TO WS-KEY
           MOVE "BRAVO" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 2 FAILED"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "CHARL" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "READ 2 FAILED"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           MOVE 3 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "READ 3 FAILED"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           IF WS-KEY = 3
               DISPLAY "KEY 3"
           ELSE
               MOVE WS-KEY TO WS-KEY-ED
               DISPLAY WS-KEY-ED
           END-IF
           CLOSE REL-FILE
           STOP RUN.
