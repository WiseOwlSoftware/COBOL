      *>--- conformance-case
      *> id: 2002-SR-12_3_4_8_2-1
      *> rules: [2002-SR-12.3.4.8.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-28]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.8.2 SR1 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "LOCKSEQ.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "ALPHA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "GAMMA" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           READ SEQ-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           READ SEQ-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           CLOSE SEQ-FILE
           STOP RUN.
