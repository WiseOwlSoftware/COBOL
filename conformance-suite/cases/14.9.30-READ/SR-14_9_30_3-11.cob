      *>--- conformance-case
      *> id: SR-14_9_30_3-11
      *> rules: [SR-14.9.30.3-11, 2014-SR-14.9.29.2-9, GR-12.4.5.5.3-3,
      *>    2014-GR-12.4.4.4.3-3, 2002-GR-12.3.4.4.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.3 SR11 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "RDKEYIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS ALT-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 REC-KEY  PIC X(4).
           05 ALT-KEY  PIC X(4).
           05 REC-DATA PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "K001" TO REC-KEY
           MOVE "A002" TO ALT-KEY
           MOVE "ALPHA1" TO REC-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "W1 ERR"
           END-WRITE
           MOVE "K002" TO REC-KEY
           MOVE "A001" TO ALT-KEY
           MOVE "BRAVO2" TO REC-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "W2 ERR"
           END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE SPACES TO IDX-REC
           MOVE "A001" TO ALT-KEY
           READ IDX-FILE KEY IS ALT-KEY
               INVALID KEY DISPLAY "NOT FOUND 1"
               NOT INVALID KEY DISPLAY REC-KEY " " REC-DATA
           END-READ
           MOVE SPACES TO IDX-REC
           MOVE "K001" TO REC-KEY
           READ IDX-FILE KEY IS REC-KEY
               INVALID KEY DISPLAY "NOT FOUND 2"
               NOT INVALID KEY DISPLAY ALT-KEY " " REC-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
