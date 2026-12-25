      *>--- conformance-case
      *> id: 2002-GR-13_7-p1
      *> rules: [2002-GR-13.7-p1, 2014-GR-13.8-p1, 2002-FMT-13.7.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.7 p1 (Data division). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Report section:
      *> each RD followed by report groups. LINE-COUNTER is 3 after DTL1
      *> (LINE 3), 5 after DTL2 (PLUS 2), 7 for RPT2's DTL3 (LINE 7); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE1 ASSIGN TO "RPTOUT1".
           SELECT RPT-FILE2 ASSIGN TO "RPTOUT2".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE1
           REPORT IS RPT1.
       FD  RPT-FILE2
           REPORT IS RPT2.
       WORKING-STORAGE SECTION.
       01  WS-LINE PIC Z9.
       REPORT SECTION.
       RD  RPT1
           PAGE LIMIT IS 20 LINES.
       01  DTL1 TYPE IS DETAIL LINE NUMBER IS 3.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       01  DTL2 TYPE IS DETAIL LINE NUMBER IS PLUS 2.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "WORLD".
       RD  RPT2
           PAGE LIMIT IS 20 LINES.
       01  DTL3 TYPE IS DETAIL LINE NUMBER IS 7.
           05  COLUMN NUMBER IS 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE1 RPT-FILE2
           INITIATE RPT1 RPT2
           GENERATE DTL1
           GENERATE DTL2
           GENERATE DTL3
           MOVE LINE-COUNTER OF RPT1 TO WS-LINE
           DISPLAY "R1 LINE" WS-LINE
           MOVE LINE-COUNTER OF RPT2 TO WS-LINE
           DISPLAY "R2 LINE" WS-LINE
           TERMINATE RPT1 RPT2
           CLOSE RPT-FILE1 RPT-FILE2
           DISPLAY "DONE"
           STOP RUN.
