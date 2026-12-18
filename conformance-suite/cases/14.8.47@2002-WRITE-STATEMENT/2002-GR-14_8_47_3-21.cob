      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-21
      *> rules: [2002-GR-14.8.47.3-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR21 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADVTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 20 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N    PIC 9 VALUE 3.
       01  WS-LC   PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "OPEN " WS-LC
           MOVE "LINE A" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "AFT2 " WS-LC
           MOVE "LINE B" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 0 LINES
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "BEF0 " WS-LC
           MOVE "LINE C" TO PRT-REC
           WRITE PRT-REC
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "DFLT " WS-LC
           MOVE "LINE D" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING WS-N LINES
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "BEFN " WS-LC
           MOVE "LINE E" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING PAGE
           MOVE LINAGE-COUNTER TO WS-LC
           DISPLAY "PAGE " WS-LC
           CLOSE PRT-FILE
           STOP RUN.
