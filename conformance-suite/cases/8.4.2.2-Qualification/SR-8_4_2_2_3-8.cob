      *>--- conformance-case
      *> id: SR-8_4_2_2_3-8
      *> rules: [SR-8.4.2.2.3-8, 2014-SR-8.4.1.1.2-8,
      *>    2014-SR-8.4.1.1.2-3, SR-8.4.2.2.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.3 SR8 (Qualification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-A ASSIGN TO "RPTA"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RPT-B ASSIGN TO "RPTB"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-A
           LINAGE IS 10 LINES.
       01  REC-A PIC X(20).
       FD  RPT-B
           LINAGE IS 10 LINES.
       01  REC-B PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 99.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-A RPT-B
           MOVE LINAGE-COUNTER OF RPT-A TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "A=" WS-N-E
           MOVE LINAGE-COUNTER OF RPT-B TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "B=" WS-N-E
           MOVE "LINE A" TO REC-A
           WRITE REC-A AFTER ADVANCING 2 LINES
           MOVE "LINE B" TO REC-B
           WRITE REC-B AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER OF RPT-A TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "A=" WS-N-E
           MOVE LINAGE-COUNTER IN RPT-B TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "B=" WS-N-E
           CLOSE RPT-A RPT-B
           STOP RUN.
