      *>--- conformance-case
      *> id: SR-14_9_51_3-2
      *> rules: [SR-14.9.51.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.3 SR2 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "WRSEQ.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC              PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-SECOND            PIC X(10) VALUE "SECOND".
       01  WS-EOF               PIC X VALUE "N".
       01  WS-COUNT             PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "FIRST" TO SEQ-REC
           WRITE SEQ-REC
           WRITE SEQ-REC FROM WS-SECOND
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-COUNT
                       DISPLAY "[" SEQ-REC "]"
               END-READ
           END-PERFORM
           CLOSE SEQ-FILE
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           STOP RUN.
