      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p4
      *> rules: [2002-GR-9.1.15-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.15 p4 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKRE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  R-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELF
           MOVE 1 TO WS-KEY
           MOVE "ALPHA" TO R-REC
           WRITE R-REC
           MOVE 2 TO WS-KEY
           MOVE "BETA" TO R-REC
           WRITE R-REC
           CLOSE RELF
           OPEN I-O RELF
           MOVE 1 TO WS-KEY
           READ RELF WITH LOCK
           DISPLAY "LOCKED " WS-ST " " R-REC
           MOVE SPACES TO R-REC
           MOVE 1 TO WS-KEY
           READ RELF WITH LOCK
           DISPLAY "REREAD " WS-ST " " R-REC
           MOVE "OMEGA" TO R-REC
           REWRITE R-REC
           DISPLAY "REWRITE " WS-ST
           MOVE SPACES TO R-REC
           MOVE 1 TO WS-KEY
           READ RELF
           DISPLAY "AFTER " WS-ST " " R-REC
           CLOSE RELF
           STOP RUN.
