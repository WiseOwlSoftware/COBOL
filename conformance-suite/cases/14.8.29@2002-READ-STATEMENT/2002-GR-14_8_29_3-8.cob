      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-8
      *> rules: [2002-GR-14.8.29.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR8 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR8: if record locking is enabled and the record
      *> is locked by another file connector, absent RETRY the record
      *> operation conflict condition exists; what the text leaves to
      *> the implementor, which this test does not show: B.3: 'The LOCK
      *> MODE clause in the file control entry and all of the record
      *> locking phrases on the input-output statements are dependent on
      *> the capability of the processor'; SHARING likewise. Whether
      *> locks exist is open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK1
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  RK1 PIC 9(4) VALUE 0.
       01  FS1 PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       M-1.
           OPEN OUTPUT F1
           MOVE 1 TO RK1
           MOVE "RECORD-ONE" TO R1
           WRITE R1
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE
           CLOSE F1
           OPEN INPUT F1
           MOVE 1 TO RK1
           READ F1
               INVALID KEY DISPLAY "READ FAILED"
               NOT INVALID KEY DISPLAY "READ OK"
           END-READ
           DISPLAY FS1
           DISPLAY R1
           CLOSE F1
           STOP RUN.
