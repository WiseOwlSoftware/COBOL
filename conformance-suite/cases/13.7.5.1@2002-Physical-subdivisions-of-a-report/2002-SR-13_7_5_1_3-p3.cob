      *>--- conformance-case
      *> id: 2002-SR-13_7_5_1_3-p3
      *> rules: [2002-SR-13.7.5.1.3-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.5.1.3 p3 (Physical subdivisions of a report). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTFN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "ABCDE".
       01  WS-NUM  PIC 999 VALUE 123.
       01  WS-N    PIC 99.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS 1.
           05 R-NAME COLUMN 1 PIC X(5) SOURCE WS-NAME.
           05 R-NUM  COLUMN 10 PIC 999 SOURCE WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH (R-NAME) TO WS-N
           DISPLAY WS-N
           MOVE FUNCTION LENGTH (R-NUM) TO WS-N
           DISPLAY WS-N
           IF FUNCTION LENGTH (R-NAME) = 5
               DISPLAY "ELEMENTARY OK"
           END-IF
           STOP RUN.
