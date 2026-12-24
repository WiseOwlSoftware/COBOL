      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_27
      *> rules: [2002-GR-14.5.12.1.5-T14.27]
      *> accept: [2002]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 27 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-EOP-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOPOVF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "EOPOVF.OUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT
           LINAGE IS 2 LINES.
       01  PRT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT
           MOVE "LINE ONE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           MOVE "LINE TWO" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           MOVE "LINE THREE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           DISPLAY "CONTINUED"
           CLOSE PRT
           STOP RUN.
