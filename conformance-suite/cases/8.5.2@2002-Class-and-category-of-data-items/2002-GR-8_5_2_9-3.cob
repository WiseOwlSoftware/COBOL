      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-3
      *> rules: [2002-GR-8.5.2.9-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.9 GR3 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "LCRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(3).
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           COMPUTE WS-N = LINE-COUNTER + 5
           DISPLAY WS-N
           IF LINE-COUNTER = ZERO
               DISPLAY "LINE-COUNTER IS ZERO"
           ELSE
               DISPLAY "LINE-COUNTER NOT ZERO"
           END-IF
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
