      *>--- conformance-case
      *> id: 2002-GR-12_3_4_9_2-5
      *> rules: [2002-GR-12.3.4.9.2-5]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.9.2 GR5 (ORGANIZATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORGDEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "ORGDEF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "AAA" TO SEQ-REC
           WRITE SEQ-REC AFTER ADVANCING 1 LINE
           CLOSE SEQ-FILE
           DISPLAY "OK"
           STOP RUN.
