      *>--- conformance-case
      *> id: 2002-SR-13_3_4_2-8
      *> rules: [2002-SR-13.3.4.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.4.2 SR8 (File description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> portability rules forbid DISPLAYing an unedited numeric item;
      *> DISPLAY "GENERATED " WS-COUNT shows PIC 9 WS-COUNT directly, so
      *> its device form is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTREF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-ED PIC Z VALUE ZERO.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           DISPLAY "OPENED"
           INITIATE RPT
           GENERATE DET
           ADD 1 TO WS-COUNT
           GENERATE DET
           ADD 1 TO WS-COUNT
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "CLOSED"
           MOVE WS-COUNT TO WS-COUNT-ED
           DISPLAY "GENERATED " WS-COUNT-ED
           STOP RUN.
