      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-17
      *> rules: [2002-SR-14.8.47.2-17]
      *> accept: [2002]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR17 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR17: ADVANCING PAGE and END-OF-PAGE shall not
      *> both be specified in a single WRITE; the test puts each in its
      *> own WRITE, the permitted form, so acceptance shows the rule;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR21: 'If the physical file does not support vertical
      *> positioning, the ADVANCING and END-OF-PAGE phrases are
      *> ignored.' Whether the disk file PRTOUT supports vertical
      *> positioning is left open, so 'NOT EOP' need not appear (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-21); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRPAGE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE "HEADING LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           DISPLAY "STATUS " WS-STAT
           MOVE "DETAIL LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   CONTINUE
               NOT AT END-OF-PAGE
                   CONTINUE
           END-WRITE
           DISPLAY "STATUS " WS-STAT
           CLOSE PRT-FILE
           DISPLAY "DONE"
           STOP RUN.
