      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-17
      *> rules: [2002-GR-14.8.26.3-17]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-18]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.3 GR17 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How can a conforming 2002 program observe the current
      *> volume pointer of a multi-reel/unit file, given that reel/unit
      *> layout and volume switching are left to the implementor? Placed
      *> from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENVOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "OPENVOL.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "AAAA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BBBB" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN EXTEND SEQ-FILE
           MOVE "CCCC" TO SEQ-REC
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
           CLOSE SEQ-FILE
           OPEN I-O SEQ-FILE
           READ SEQ-FILE
               AT END
                   DISPLAY "NO RECORD"
               NOT AT END
                   DISPLAY "FIRST " SEQ-REC
           END-READ
           CLOSE SEQ-FILE
           STOP RUN.
