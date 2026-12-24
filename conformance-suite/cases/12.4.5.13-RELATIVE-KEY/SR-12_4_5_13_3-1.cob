      *>--- conformance-case
      *> id: SR-12_4_5_13_3-1
      *> rules: [SR-12.4.5.13.3-1, 2014-SR-12.4.4.12.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:12.4.4.12.2 SR1 at 2014.
      *> §2023:12.4.5.13.3 SR1 (RELATIVE KEY clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELKEYF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "AAAA" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAIL 1"
           END-WRITE
           MOVE 2 TO WS-KEY
           MOVE "BBBB" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAIL 2"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "CCCC" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAIL 3"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "INVALID 2"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           MOVE 3 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "INVALID 3"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           MOVE 5 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "INVALID 5"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           CLOSE REL-FILE
           STOP RUN.
