      *>--- conformance-case
      *> id: SR-14_9_21_3-3
      *> rules: [SR-14.9.21.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.21.3 SR3 (INITIATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * INITIATE NAMING TWO REPORTS, NOT IN AN EXCEPTION-CHECKING PERFORM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  WS-P1 PIC 9.
       01  WS-L1 PIC 9.
       01  WS-P2 PIC 9.
       01  WS-L2 PIC 9.
       01  WS-P1-E PIC X.
       01  WS-L1-E PIC X.
       01  WS-P2-E PIC X.
       01  WS-L2-E PIC X.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 20 LINES.
       01  R1-DET TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  R2
           PAGE LIMIT IS 20 LINES.
       01  R2-DET TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1 R2
           MOVE PAGE-COUNTER IN R1 TO WS-P1
           MOVE LINE-COUNTER IN R1 TO WS-L1
           MOVE PAGE-COUNTER IN R2 TO WS-P2
           MOVE LINE-COUNTER IN R2 TO WS-L2
           MOVE WS-P1 TO WS-P1-E
           DISPLAY "P1=" WS-P1-E
           MOVE WS-L1 TO WS-L1-E
           DISPLAY "L1=" WS-L1-E
           MOVE WS-P2 TO WS-P2-E
           DISPLAY "P2=" WS-P2-E
           MOVE WS-L2 TO WS-L2-E
           DISPLAY "L2=" WS-L2-E
           TERMINATE R1 R2
           CLOSE RPT-FILE
           STOP RUN.
