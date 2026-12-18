      *>--- conformance-case
      *> id: 2002-GR-13_16_32_3-8
      *> rules: [2002-GR-13.16.32.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.32.3 GR8 (LINAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 2 LINES
           LINES AT TOP 0
           LINES AT BOTTOM 0.
       01  PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  LC PIC 9.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT-FILE
           MOVE "A" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "LC=" LC
           MOVE "B" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "LC=" LC
           MOVE "C" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "LC=" LC
           CLOSE PRT-FILE
           STOP RUN.
