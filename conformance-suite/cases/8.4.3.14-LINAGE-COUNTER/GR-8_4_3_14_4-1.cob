      *>--- conformance-case
      *> id: GR-8_4_3_14_4-1
      *> rules: [GR-8.4.3.14.4-1]
      *> accept: {from: 2023}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.14.4 GR1 (LINAGE-COUNTER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.34.4 GR7c2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "LCTEST.OUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT
           LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 99.
       01  WS-E PIC Z9.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           COMPUTE WS-N = LINAGE-COUNTER * 7
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           MOVE "LINE" TO PRT-REC
           WRITE PRT-REC BEFORE ADVANCING 2 LINES
           COMPUTE WS-N = LINAGE-COUNTER * 7
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           MOVE LINAGE-COUNTER TO WS-E
           DISPLAY "E=" WS-E
           CLOSE PRT
           STOP RUN.
