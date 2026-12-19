      *>--- conformance-case
      *> id: SR-14_9_10_3-3
      *> rules: [SR-14.9.10.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.10.3 SR3 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELFILE ASSIGN TO "RELFILE.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RELFILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELFILE
           MOVE 1 TO WS-KEY
           MOVE "ONE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAIL 1"
           END-WRITE
           MOVE 2 TO WS-KEY
           MOVE "TWO" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAIL 2"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "THREE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAIL 3"
           END-WRITE
           CLOSE RELFILE
           OPEN I-O RELFILE
           MOVE 2 TO WS-KEY
           DELETE RELFILE RECORD
               INVALID KEY DISPLAY "DELETE FAIL"
           END-DELETE
           DISPLAY "DELETE " WS-STAT
           MOVE 2 TO WS-KEY
           READ RELFILE
               INVALID KEY DISPLAY "KEY 2 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "KEY 2 FOUND"
           END-READ
           MOVE 3 TO WS-KEY
           READ RELFILE
               INVALID KEY DISPLAY "KEY 3 INVALID"
               NOT INVALID KEY DISPLAY "KEY 3 " REL-REC(1:5)
           END-READ
           CLOSE RELFILE
           STOP RUN.
