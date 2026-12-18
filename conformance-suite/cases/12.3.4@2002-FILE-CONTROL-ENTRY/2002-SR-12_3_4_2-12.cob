      *>--- conformance-case
      *> id: 2002-SR-12_3_4_2-12
      *> rules: [2002-SR-12.3.4.2-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.2 SR12 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR12SEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "SR12SEQ.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC          PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT          PIC XX.
       01  WS-EOF           PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           DISPLAY "OPEN-OUT " WS-STAT
           MOVE "FIRST" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "SECOND" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           DISPLAY "OPEN-IN " WS-STAT
           PERFORM UNTIL WS-EOF = "Y"
               READ SEQ-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "REC " SEQ-REC
               END-READ
           END-PERFORM
           DISPLAY "EOF " WS-STAT
           CLOSE SEQ-FILE
           STOP RUN.
