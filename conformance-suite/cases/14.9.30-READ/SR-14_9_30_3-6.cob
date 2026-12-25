      *>--- conformance-case
      *> id: SR-14_9_30_3-6
      *> rules: [SR-14.9.30.3-6, 2014-SR-14.9.29.2-5, GR-14.9.30.1-p1,
      *>    2014-GR-14.9.29-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.3 SR6 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDREAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "REC-ONE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 1 FAILED"
           END-WRITE
           MOVE 2 TO WS-KEY
           MOVE "REC-TWO" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 2 FAILED"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "REC-THR" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "KEY 2 INVALID"
               NOT INVALID KEY DISPLAY "READ 2 " REL-REC
           END-READ
           MOVE 5 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "KEY 5 INVALID"
               NOT INVALID KEY DISPLAY "READ 5 " REL-REC
           END-READ
           CLOSE REL-FILE
           STOP RUN.
