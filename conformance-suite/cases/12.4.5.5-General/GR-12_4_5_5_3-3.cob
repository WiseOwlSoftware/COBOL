      *>--- conformance-case
      *> id: GR-12_4_5_5_3-3
      *> rules: [GR-12.4.5.5.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.5.3 GR3 (General). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELRAND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELRAND.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT REL-FILE
           MOVE 3 TO WS-KEY
           MOVE "THREE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "BAD WRITE 3"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "ONE" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "BAD WRITE 1"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 1 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "NO 1"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           MOVE 3 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "NO 3"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           MOVE 2 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "NO 2"
               NOT INVALID KEY DISPLAY REL-REC
           END-READ
           CLOSE REL-FILE
           STOP RUN.
