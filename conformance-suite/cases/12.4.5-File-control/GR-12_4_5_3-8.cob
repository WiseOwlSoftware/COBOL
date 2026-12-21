      *>--- conformance-case
      *> id: GR-12_4_5_3-8
      *> rules: [GR-12.4.5.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.3 GR8 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "SEQTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT SEQ-FILE
           MOVE "ALPHA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BRAVO" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "DELTA" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY SEQ-REC
               END-READ
           END-PERFORM
           DISPLAY "EOF " WS-STAT
           CLOSE SEQ-FILE
           STOP RUN.
