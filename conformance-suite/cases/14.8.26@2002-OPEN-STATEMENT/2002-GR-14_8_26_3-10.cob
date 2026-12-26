      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-10
      *> rules: [2002-GR-14.8.26.3-10, 2014-GR-14.9.26.3-24,
      *>    2002-GR-14.8.26.3-24]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.3 GR10 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENREW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "OPENREWF"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "AAA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BBB" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE INTO WS-REC
               AT END MOVE "EOF" TO WS-REC
           END-READ
           READ SEQ-FILE INTO WS-REC
               AT END MOVE "EOF" TO WS-REC
           END-READ
           DISPLAY "FIRST OPEN READ 2: " WS-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE INTO WS-REC
               AT END MOVE "EOF" TO WS-REC
           END-READ
           DISPLAY "SECOND OPEN READ 1: " WS-REC
           CLOSE SEQ-FILE
           STOP RUN.
