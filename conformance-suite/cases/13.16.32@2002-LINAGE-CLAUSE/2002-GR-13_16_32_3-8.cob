      *>--- conformance-case
      *> id: 2002-GR-13_16_32_3-8
      *> rules: [2002-GR-13.16.32.3-8]
      *> accept: [2002]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.3 GR8 (LINAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR8: Each logical page is contiguous to the next
      *> with no additional spacing provided. GR7c4: LINAGE-COUNTER
      *> reset to one at first line of each succeeding logical page;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR1: 'no necessary relationship between logical page
      *> and physical page'; how vertical positioning appears in the
      *> output file or device is processor-dependent, so missing or
      *> added spacing between pages cannot be observed portably
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-21); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
           LINES AT TOP 1
           LINES AT BOTTOM 1.
       01  PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  LC PIC Z.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT-FILE
           MOVE "A" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "LC=" LC
           MOVE "B" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "LC=" LC
           MOVE "C" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           DISPLAY "LC=" LC
           CLOSE PRT-FILE
           STOP RUN.
