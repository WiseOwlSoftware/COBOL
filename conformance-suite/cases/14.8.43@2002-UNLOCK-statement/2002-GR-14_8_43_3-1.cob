      *>--- conformance-case
      *> id: 2002-GR-14_8_43_3-1
      *> rules: [2002-GR-14.8.43.3-1, 2014-GR-14.9.43.3-1,
      *>    2014-FMT-14.9.43.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-28, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:14.8.43.3 GR1 (UNLOCK statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: record locks of the file connector are
      *> released by UNLOCK; presence or absence of any record locks
      *> does not affect the success of the execution of the UNLOCK
      *> statement; what the text leaves to the implementor, which this
      *> test does not show: B.3 28: LOCK MODE clause and all record
      *> locking phrases 'are dependent on the capability of the
      *> processor', so whether a lock exists to release is open; B.3
      *> 16: OPEN I-O depends on a mass storage device (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLKTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "UNLKTEST"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "RECORD-ONE" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY TREC
           UNLOCK TFILE
           DISPLAY "FIRST UNLOCK " FS(1:1)
           UNLOCK TFILE RECORDS
           DISPLAY "SECOND UNLOCK " FS(1:1)
           CLOSE TFILE
           DISPLAY "DONE"
           STOP RUN.
