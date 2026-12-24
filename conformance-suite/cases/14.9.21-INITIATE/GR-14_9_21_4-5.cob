      *>--- conformance-case
      *> id: GR-14_9_21_4-5
      *> rules: [GR-14.9.21.4-5, 2014-GR-14.9.20.3-5]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.21.4 GR5 (INITIATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITMULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  W-PC PIC 9.
       01  W-LC PIC 99.
       01  W-PC-E PIC X.
       01  W-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 20 LINES.
       01  TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "R1DET".
       RD  R2
           PAGE LIMIT IS 20 LINES.
       01  TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "R2DET".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1 R2
           MOVE PAGE-COUNTER OF R1 TO W-PC
           MOVE W-PC TO W-PC-E
           DISPLAY "R1 PAGE " W-PC-E
           MOVE LINE-COUNTER OF R1 TO W-LC
           MOVE W-LC TO W-LC-E
           DISPLAY "R1 LINE " W-LC-E
           MOVE PAGE-COUNTER OF R2 TO W-PC
           MOVE W-PC TO W-PC-E
           DISPLAY "R2 PAGE " W-PC-E
           MOVE LINE-COUNTER OF R2 TO W-LC
           MOVE W-LC TO W-LC-E
           DISPLAY "R2 LINE " W-LC-E
           TERMINATE R1 R2
           CLOSE RPT-FILE
           STOP RUN.
