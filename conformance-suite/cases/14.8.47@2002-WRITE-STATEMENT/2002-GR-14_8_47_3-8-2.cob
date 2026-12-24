      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-8-2
      *> rules: [2002-GR-14.8.47.3-8]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR8 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR8: If record locks have an effect for the write
      *> file connector and the WITH LOCK phrase is specified, the
      *> record lock ... is set when the WRITE is successful; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 28: 'The LOCK MODE clause ... and all of the record locking
      *> phrases on the input-output statements are dependent on the
      *> capability of the processor'; B.3 24 does the same for SHARING.
      *> Whether the lock blocks F2 (status 51) is open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-28); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRLOCK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "WLOCKRF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY1
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS WS-S1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1             PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY1        PIC 9(4) VALUE 0.
       01  WS-S1          PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN I-O F1
           MOVE 1 TO WS-KEY1
           MOVE "LOCKED-REC" TO R1
           WRITE R1 WITH LOCK
               INVALID KEY DISPLAY "WRITE INVALID"
           END-WRITE
           DISPLAY "WRITE " WS-S1
           MOVE SPACES TO R1
           MOVE 1 TO WS-KEY1
           READ F1
               INVALID KEY DISPLAY "READ INVALID"
           END-READ
           DISPLAY "READ " WS-S1
           DISPLAY R1
           CLOSE F1
           STOP RUN.
