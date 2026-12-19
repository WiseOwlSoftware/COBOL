      *>--- conformance-case
      *> id: SR-14_9_27_3-2
      *> rules: [SR-14.9.27.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-34]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.27.3 SR2 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "EXTDEMO.DAT"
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
       01  WS-CNT  PIC 9 VALUE 0.
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
           OPEN OUTPUT SEQ-FILE
           MOVE "FIRST" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "SECND" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN EXTEND SEQ-FILE
           DISPLAY "EXTEND STATUS " WS-STAT
           MOVE "THIRD" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-CNT
                       MOVE WS-CNT TO WS-CNT-E
                       DISPLAY "REC " WS-CNT-E " " SEQ-REC
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
           STOP RUN.
