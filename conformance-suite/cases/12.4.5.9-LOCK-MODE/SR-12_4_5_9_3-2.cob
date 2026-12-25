      *>--- conformance-case
      *> id: SR-12_4_5_9_3-2
      *> rules: [SR-12.4.5.9.3-2, 2014-FMT-12.4.4.1,
      *>    2014-SR-12.4.4.8.2-1, 2014-FMT-12.4.4.8.1, FMT-12.4.5.9.2,
      *>    FMT-12.4.5.1]
      *> accept: {from: 2014}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.9.3 SR2 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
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
               LOCK MODE IS AUTOMATIC WITH LOCK ON RECORD
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "FIRST" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "SECOND" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SEQ-REC
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           DISPLAY "DONE"
           STOP RUN.
