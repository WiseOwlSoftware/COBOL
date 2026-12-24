      *>--- conformance-case
      *> id: GR-14_9_10_4-4
      *> rules: [GR-14.9.10.4-4, 2014-GR-14.9.9.3-4, 2014-GR-14.9.9.3-5,
      *>    DOC-A.3-31]
      *> accept: {from: 2014}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR4 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELDEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELDELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "REC1" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "W1 BAD" END-WRITE
           MOVE 2 TO WS-KEY
           MOVE "REC2" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "W2 BAD" END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "REC3" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "W3 BAD" END-WRITE
           CLOSE REL-FILE
           OPEN I-O REL-FILE
           MOVE 2 TO WS-KEY
           DELETE REL-FILE
               INVALID KEY DISPLAY "DEL2 INVALID"
               NOT INVALID KEY DISPLAY "DEL2 OK"
           END-DELETE
           MOVE 2 TO WS-KEY
           DELETE REL-FILE
               INVALID KEY DISPLAY "DEL2 AGAIN INVALID"
               NOT INVALID KEY DISPLAY "DEL2 AGAIN OK"
           END-DELETE
           MOVE 5 TO WS-KEY
           DELETE REL-FILE
               INVALID KEY DISPLAY "DEL5 INVALID"
               NOT INVALID KEY DISPLAY "DEL5 OK"
           END-DELETE
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "READ2 MISSING"
               NOT INVALID KEY DISPLAY "READ2 " REL-REC
           END-READ
           MOVE 3 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "READ3 MISSING"
               NOT INVALID KEY DISPLAY "READ3 " REL-REC(1:4)
           END-READ
           CLOSE REL-FILE
           STOP RUN.
