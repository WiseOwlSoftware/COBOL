      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p6
      *> rules: [2002-GR-9.1.15-p6]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:9.1.15 p6 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which circumstances besides a locked logical record (index
      *> reorganization, locked block) does this implementor define as
      *> returning record-locked status, and can they arise for a single
      *> file connector? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-FS  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELF
           MOVE 1 TO WS-KEY
           MOVE "AAA1" TO REL-REC
           WRITE REL-REC
           MOVE 2 TO WS-KEY
           MOVE "BBB2" TO REL-REC
           WRITE REL-REC
           MOVE 3 TO WS-KEY
           MOVE "CCC3" TO REL-REC
           WRITE REL-REC
           DISPLAY "WRITE " WS-FS
           CLOSE RELF
           OPEN I-O RELF
           MOVE 2 TO WS-KEY
           READ RELF
           DISPLAY "READ2 " WS-FS " " REL-REC
           MOVE "XXX2" TO REL-REC
           REWRITE REL-REC
           DISPLAY "REWR2 " WS-FS
           MOVE 1 TO WS-KEY
           READ RELF
           DISPLAY "READ1 " WS-FS " " REL-REC
           MOVE 2 TO WS-KEY
           READ RELF
           DISPLAY "READ2 " WS-FS " " REL-REC
           CLOSE RELF
           STOP RUN.
