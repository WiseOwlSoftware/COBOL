      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-21
      *> rules: [2002-GR-14.8.47.3-21]
      *> accept: [2002]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR21 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR21: "If the physical file does not support
      *> vertical positioning, the ADVANCING and END-OF-PAGE phrases are
      *> ignored." Also, WS-LC PIC 99 is an unedited numeric item
      *> DISPLAYed; what the text leaves to the implementor, which this
      *> test does not show: GR21 "If the physical file does not support
      *> vertical positioning, the ADVANCING and END-OF-PAGE phrases are
      *> ignored" leaves open whether a file ASSIGNed to "PRTOUT"
      *> advances at all. So the LINAGE-COUNTER values after each
      *> ADVANCING are not fixed by the 2002 text (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-21); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADVTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 20 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9 VALUE 3.
       01  WS-ST   PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           DISPLAY "OPEN " WS-ST
           MOVE "LINE A" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 2 LINES
           DISPLAY "AFT2 " WS-ST
           MOVE "LINE B" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 0 LINES
           DISPLAY "BEF0 " WS-ST
           MOVE "LINE C" TO PRT-REC
           WRITE PRT-REC
           DISPLAY "DFLT " WS-ST
           MOVE "LINE D" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING WS-N LINES
           DISPLAY "BEFN " WS-ST
           MOVE "LINE E" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           DISPLAY "PAGE " WS-ST
           CLOSE PRT-FILE
           STOP RUN.
