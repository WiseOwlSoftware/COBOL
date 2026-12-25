      *>--- conformance-case
      *> id: GR-14_9_45_4-2
      *> rules: [GR-14.9.45.4-2, DOC-A.4.11-23, 2014-GR-14.9.41.3-2, 2014-DOC-A.4.10-23]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.45.4 GR2 (SUPPRESS statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPPTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC 9 VALUE 0.
       01  WS-N    PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE BEFORE REPORTING D1.
       S1-P.
           IF WS-FLAG = 1
               SUPPRESS PRINTING
               MOVE 0 TO WS-FLAG
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           MOVE 1 TO WS-FLAG
           GENERATE D1
           MOVE LINE-COUNTER OF R1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "LC1=" WS-N-E
           GENERATE D1
           MOVE LINE-COUNTER OF R1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "LC2=" WS-N-E
           GENERATE D1
           MOVE LINE-COUNTER OF R1 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY "LC3=" WS-N-E
           TERMINATE R1
           CLOSE RPT-FILE
           STOP RUN.
