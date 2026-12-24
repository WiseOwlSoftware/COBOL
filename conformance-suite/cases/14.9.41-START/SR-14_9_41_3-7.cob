      *>--- conformance-case
      *> id: SR-14_9_41_3-7
      *> rules: [SR-14.9.41.3-7, 2014-SR-14.9.37.2-7]
      *> accept: {from: 2014}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR7 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "SPLITK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY SOURCE IS R-B R-A.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  R.
           05 R-A    PIC X(3).
           05 R-B    PIC X(2).
           05 R-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "BBB" TO R-A
           MOVE "01" TO R-B
           MOVE "TWO" TO R-DATA
           WRITE R
           MOVE "AAA" TO R-A
           MOVE "02" TO R-B
           MOVE "ONE" TO R-DATA
           WRITE R
           MOVE "CCC" TO R-A
           MOVE "03" TO R-B
           MOVE "THR" TO R-DATA
           WRITE R
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE SPACES TO R-A
           MOVE "02" TO R-B
           START IDX-FILE KEY IS >= R-KEY
               INVALID KEY DISPLAY "START FAILED"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY R-DATA
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY R-DATA
           CLOSE IDX-FILE
           STOP RUN.
