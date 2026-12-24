      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p4
      *> rules: [2002-GR-9.1.15-p4, 2014-GR-9.1.15-p4]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2002-B.3-28, 2014-A.3-26, 2014-A.3-29, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:9.1.15 p4 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: A locked
      *> record may be re-accessed by the same file connector that holds
      *> the lock; what the text leaves to the implementor, which this
      *> test does not show: B.3: 'The LOCK MODE clause ... and all of
      *> the record locking phrases on the input-output statements are
      *> dependent on the capability of the processor.' Also 9.1.14:
      *> with no SHARING given 'the implementor defines the sharing
      *> mode'; status values may vary (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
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
           DISPLAY "LOCKED " R-REC
           MOVE SPACES TO R-REC
           MOVE 1 TO WS-KEY
           READ RELF WITH LOCK
           DISPLAY "REREAD " R-REC
           MOVE "OMEGA" TO R-REC
           REWRITE R-REC
           MOVE SPACES TO R-REC
           MOVE 1 TO WS-KEY
           READ RELF
           DISPLAY "AFTER " R-REC
           CLOSE RELF
           STOP RUN.
