      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-11
      *> rules: [2002-GR-14.8.33.3-11]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR11 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR11: if record locks are in effect... released at
      *> completion unless the WITH LOCK phrase is specified... c) If
      *> the WITH LOCK phrase is specified, the record lock... is set at
      *> completion; what the text leaves to the implementor, which this
      *> test does not show: B.3: 'The LOCK MODE clause in the file
      *> control entry and all of the record locking phrases on the
      *> input-output statements are dependent on the capability of the
      *> processor'. SHARING is too. Whether F2's READ meets a lock
      *> ('51') is open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWLOCKF"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAA" TO F1-REC
           WRITE F1-REC
           MOVE "BBBB" TO F1-REC
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           READ F1 WITH LOCK
           MOVE "XXXX" TO F1-REC
           REWRITE F1-REC WITH LOCK
           DISPLAY FS1
           UNLOCK F1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
