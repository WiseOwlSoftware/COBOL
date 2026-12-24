      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-10
      *> rules: [2002-GR-14.8.29.3-10]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.3 GR10 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR10 d) If lock mode is manual, the record lock
      *> ... is set only if the LOCK phrase is specified; b) NO LOCK
      *> releases a lock already held by that file connector; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 says 'The LOCK MODE clause in the file control entry and
      *> all of the record locking phrases on the input-output
      *> statements are dependent on the capability of the processor',
      *> and the SHARING phrase likewise. Whether 51 is seen is left
      *> open (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-28); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LKA ASSIGN TO "RLOCKF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KA
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS SA.
       DATA DIVISION.
       FILE SECTION.
       FD  LKA.
       01  LKA-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  KA PIC 9(4) VALUE 1.
       01  SA PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LKA
           MOVE 1 TO KA
           MOVE "REC001" TO LKA-REC
           WRITE LKA-REC
           CLOSE LKA
           OPEN I-O LKA
           MOVE 1 TO KA
           READ LKA WITH LOCK
           DISPLAY "A1 " SA
           DISPLAY LKA-REC
           READ LKA WITH NO LOCK
           DISPLAY "A2 " SA
           UNLOCK LKA RECORDS
           CLOSE LKA
           STOP RUN.
