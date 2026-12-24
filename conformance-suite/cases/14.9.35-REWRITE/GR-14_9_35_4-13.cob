      *>--- conformance-case
      *> id: GR-14_9_35_4-13
      *> rules: [GR-14.9.35.4-13]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.4 GR13 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REWPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "REWPOS.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "AAA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BBB" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "CCC" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN I-O SEQ-FILE
           READ SEQ-FILE
               AT END DISPLAY "EOF1"
           END-READ
           DISPLAY "READ1 " SEQ-REC
           MOVE "XXX" TO SEQ-REC
           REWRITE SEQ-REC
           READ SEQ-FILE
               AT END DISPLAY "EOF2"
           END-READ
           DISPLAY "READ2 " SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "FINAL " SEQ-REC
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           STOP RUN.
