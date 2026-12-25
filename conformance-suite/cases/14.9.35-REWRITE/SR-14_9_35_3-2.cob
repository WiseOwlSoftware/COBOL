      *>--- conformance-case
      *> id: SR-14_9_35_3-2
      *> rules: [SR-14.9.35.3-2, 2014-SR-14.9.33.2-2,
      *>    2002-SR-14.8.33.2-3]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.3 SR2 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.35.4 GR21) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RWRELDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "AAAA" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE INVALID"
           END-WRITE
           CLOSE REL-FILE
           OPEN I-O REL-FILE
           MOVE 1 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "READ INVALID"
           END-READ
           MOVE "BBBB" TO REL-REC
           REWRITE REL-REC
               INVALID KEY DISPLAY "REWRITE INVALID"
               NOT INVALID KEY DISPLAY "REWRITE OK"
           END-REWRITE
           MOVE 2 TO WS-KEY
           REWRITE REL-REC
               INVALID KEY DISPLAY "NO RECORD 2"
               NOT INVALID KEY DISPLAY "UNEXPECTED"
           END-REWRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 1 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "READ INVALID"
           END-READ
           DISPLAY REL-REC
           CLOSE REL-FILE
           STOP RUN.
