      *>--- conformance-case
      *> id: SR-12_4_5_13_3-3
      *> rules: [SR-12.4.5.13.3-3, 2014-SR-12.4.4.12.2-3, 2014-GR-12.4.4.12.3-2, GR-12.4.5.13.4-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.13.3 SR3 (RELATIVE KEY clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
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
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 2 TO WS-KEY
           MOVE "SECOND" TO REL-REC
           WRITE REL-REC
           MOVE 5 TO WS-KEY
           MOVE "FIFTH" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 5 TO WS-KEY
           READ REL-FILE
           DISPLAY REL-REC(1:5)
           DISPLAY WS-STAT
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY WS-KEY-E
           MOVE 2 TO WS-KEY
           READ REL-FILE
           DISPLAY REL-REC(1:6)
           DISPLAY WS-STAT
           CLOSE REL-FILE
           STOP RUN.
