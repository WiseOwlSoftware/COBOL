      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-8-legal
      *> rules: [2002-GR-13.16.41.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR8 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECSZ.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE DEPENDING ON REC-LEN.
       01  REC.
           05  CNT    PIC 9.
           05  HDR    PIC X(4).
           05  HDR-R  REDEFINES HDR PIC X(2).
           05  T      PIC X(3) OCCURS 1 TO 4 TIMES
                      DEPENDING ON CNT.
       WORKING-STORAGE SECTION.
       01  REC-LEN    PIC 99.
       01  FS         PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE 4 TO CNT
           MOVE "HEAD" TO HDR
           MOVE "AAA" TO T(1)
           MOVE "BBB" TO T(2)
           MOVE "CCC" TO T(3)
           MOVE "DDD" TO T(4)
           MOVE 17 TO REC-LEN
           WRITE REC
           DISPLAY "W1 " FS
           MOVE 1 TO CNT
           MOVE "HEAD" TO HDR
           MOVE "ZZZ" TO T(1)
           MOVE 8 TO REC-LEN
           WRITE REC
           DISPLAY "W2 " FS
           CLOSE F
           OPEN INPUT F
           MOVE 0 TO REC-LEN
           READ F
           DISPLAY "R1 " FS " " REC-LEN " " REC(1:REC-LEN)
           MOVE 0 TO REC-LEN
           READ F
           DISPLAY "R2 " FS " " REC-LEN " " REC(1:REC-LEN)
           CLOSE F
           STOP RUN.
