      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-8
      *> rules: [2002-GR-12.3.4.8.3-8]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.8.3 GR8 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: What output of a single run unit could show that a
      *> record lock was set atomically with its I-O statement, given
      *> that the text gives no observable effect without a concurrent
      *> run unit? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LOCKF ASSIGN TO "LOCKAT.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  LOCKF.
       01  LOCK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LOCKF
           MOVE "ALPHA" TO LOCK-REC
           WRITE LOCK-REC
           CLOSE LOCKF
           OPEN I-O LOCKF
           READ LOCKF WITH LOCK
           DISPLAY "READ " WS-STAT " " LOCK-REC
           MOVE "BETA " TO LOCK-REC
           REWRITE LOCK-REC
           DISPLAY "REWRITE " WS-STAT
           UNLOCK LOCKF RECORD
           CLOSE LOCKF
           OPEN INPUT LOCKF
           READ LOCKF
           DISPLAY "AFTER " LOCK-REC
           CLOSE LOCKF
           STOP RUN.
