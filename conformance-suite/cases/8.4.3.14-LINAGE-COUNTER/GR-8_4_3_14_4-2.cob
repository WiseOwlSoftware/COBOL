      *>--- conformance-case
      *> id: GR-8_4_3_14_4-2
      *> rules: [GR-8.4.3.14.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.14.4 GR2 (LINAGE-COUNTER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 20 LINES.
       01  PRT-REC            PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N               PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE LINAGE-COUNTER TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "OPEN " WS-N-E
           MOVE "LINE ONE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "W1 " WS-N-E
           MOVE "LINE TWO" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "W2 " WS-N-E
           CLOSE PRT-FILE
           STOP RUN.
