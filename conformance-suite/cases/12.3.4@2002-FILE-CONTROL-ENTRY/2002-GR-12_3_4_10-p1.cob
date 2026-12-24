      *>--- conformance-case
      *> id: 2002-GR-12_3_4_10-p1
      *> rules: [2002-GR-12.3.4.10-p1]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10 p1 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADCHR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PADTEST2.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*".
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE.
       01  PAD-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PAD-FILE
           MOVE "ALPHA" TO PAD-REC
           WRITE PAD-REC
           CLOSE PAD-FILE
           MOVE SPACES TO PAD-REC
           OPEN INPUT PAD-FILE
           READ PAD-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY PAD-REC
           END-READ
           CLOSE PAD-FILE
           DISPLAY "PADDING ACCEPTED"
           STOP RUN.
