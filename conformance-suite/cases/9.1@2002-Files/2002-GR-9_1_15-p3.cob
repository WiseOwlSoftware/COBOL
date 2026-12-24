      *>--- conformance-case
      *> id: 2002-GR-9_1_15-p3
      *> rules: [2002-GR-9.1.15-p3]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:9.1.15 p3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 9.1.15
      *> p3: for manual locking the application sets and releases locks
      *> with locking phrases on I-O statements and the UNLOCK
      *> statement; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 28: LOCK MODE and all record
      *> locking phrases 'are dependent on the capability of the
      *> processor'; item 24 does the same for SHARING. Whether READ
      *> WITH LOCK locks, and whether BFILE then gets 51, is left open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-28); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKMAN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AFILE ASSIGN TO "LOCKTST"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               FILE STATUS IS WS-STA.
       DATA DIVISION.
       FILE SECTION.
       FD  AFILE.
       01  AREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STA PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT AFILE
           MOVE "ALPHA" TO AREC
           WRITE AREC
           CLOSE AFILE
           OPEN I-O AFILE
           READ AFILE WITH LOCK
           DISPLAY WS-STA
           DISPLAY AREC
           UNLOCK AFILE RECORD
           CLOSE AFILE
           DISPLAY "DONE"
           STOP RUN.
