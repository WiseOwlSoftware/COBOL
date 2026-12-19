      *>--- conformance-case
      *> id: SR-12_4_5_2-10
      *> rules: [SR-12.4.5.2-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.2 SR10 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELRNDF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 3 TO WS-KEY
           MOVE "THREE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "W3 BAD"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "FIRST" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "W1 BAD"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 3 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "R3 BAD"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           MOVE 1 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "R1 BAD"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "NO 2"
               NOT INVALID KEY DISPLAY "HAS 2"
           END-READ
           DISPLAY WS-STAT
           CLOSE REL-FILE
           STOP RUN.
