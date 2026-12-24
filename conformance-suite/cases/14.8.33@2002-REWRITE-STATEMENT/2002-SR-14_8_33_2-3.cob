      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-3
      *> rules: [2002-SR-14.8.33.2-3]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR3 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REWSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "REWSEQ.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT SEQ-FILE
           MOVE "ALPHA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BETA" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN I-O SEQ-FILE
           READ SEQ-FILE
           MOVE "GAMMA" TO SEQ-REC
           REWRITE SEQ-REC
           DISPLAY "STATUS " WS-FS
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
           DISPLAY SEQ-REC(1:5)
           READ SEQ-FILE
           DISPLAY SEQ-REC(1:4)
           CLOSE SEQ-FILE
           STOP RUN.
