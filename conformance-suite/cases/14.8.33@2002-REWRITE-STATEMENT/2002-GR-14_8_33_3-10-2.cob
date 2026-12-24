      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-10-2
      *> rules: [2002-GR-14.8.33.3-10]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.3 GR10 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR10: if record locking is enabled and the record
      *> is locked by another file connector ... the record operation
      *> conflict condition exists ... c) The REWRITE statement is
      *> unsuccessful; what the text leaves to the implementor, which
      *> this test does not show: B.3 item 28: 'The LOCK MODE clause in
      *> the file control entry and all of the record locking phrases
      *> ... are dependent on the capability of the processor'; item 24
      *> does the same for SHARING. Whether F1's READ locks the record,
      *> so F2's REWRITE fails with '51', is left open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RWLOCK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS F1-KEY
               FILE STATUS IS WS-S1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05 F1-KEY           PIC X(2).
           05 F1-DATA          PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-S1               PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "01" TO F1-KEY
           MOVE "OLDVALUE" TO F1-DATA
           WRITE F1-REC
           CLOSE F1
           OPEN I-O F1
           MOVE "01" TO F1-KEY
           READ F1
           DISPLAY "READ F1 " WS-S1
           MOVE "NEWVALUE" TO F1-DATA
           REWRITE F1-REC
           DISPLAY "REWRITE F1 " WS-S1
           CLOSE F1
           OPEN INPUT F1
           MOVE "01" TO F1-KEY
           READ F1
           DISPLAY "DATA " F1-DATA
           CLOSE F1
           STOP RUN.
