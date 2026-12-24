      *>--- conformance-case
      *> id: SR-14_9_6_3-1
      *> rules: [SR-14.9.6.3-1, 2014-SR-14.9.6.2-1,
      *>    DOC-A.3-30]
      *> accept: {from: 2002}
      *> requires: [A.3-30]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.3 SR1 (CLOSE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "CLSNRW.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC          PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT          PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "RECORD-ONE" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE WITH NO REWIND
           DISPLAY "CLOSE CLASS " WS-STAT(1:1)
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           CLOSE SEQ-FILE
           STOP RUN.
