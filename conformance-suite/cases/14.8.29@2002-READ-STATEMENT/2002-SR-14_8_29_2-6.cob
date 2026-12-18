      *>--- conformance-case
      *> id: 2002-SR-14_8_29_2-6
      *> rules: [2002-SR-14.8.29.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.2 SR6 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRAND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RDRANDF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD REL-FILE.
       01 REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9(4).
       01 WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "ALPHA" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 1 FAILED"
           END-WRITE
           MOVE 3 TO WS-KEY
           MOVE "GAMMA" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 3 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "NO RECORD 3"
               NOT INVALID KEY DISPLAY REL-REC(1:5)
           END-READ
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "NO RECORD 2 " WS-STAT
               NOT INVALID KEY DISPLAY "FOUND 2"
           END-READ
           MOVE 1 TO WS-KEY
           READ REL-FILE
           DISPLAY REL-REC(1:5) " " WS-STAT
           CLOSE REL-FILE
           STOP RUN.
