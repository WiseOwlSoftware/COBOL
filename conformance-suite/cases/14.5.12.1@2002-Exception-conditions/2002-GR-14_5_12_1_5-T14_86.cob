      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_86
      *> rules: [2002-GR-14.5.12.1.5-T14.86]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 86 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Suite rule 4: never DISPLAY an unedited numeric
      *> item. WS-LINE is PIC 9 and is DISPLAYed twice; the program must
      *> MOVE it to a numeric-edited item and DISPLAY that; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLOVLP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-TEXT     PIC X(5) VALUE "ALPHA".
       01  WS-LINE     PIC Z.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 20 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-TEXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           MOVE LINE-COUNTER OF RPT TO WS-LINE
           DISPLAY "LINE " WS-LINE
           MOVE "BETA " TO WS-TEXT
           GENERATE DETAIL-LINE
           MOVE LINE-COUNTER OF RPT TO WS-LINE
           DISPLAY "LINE " WS-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO OVERLAP"
           ELSE
               DISPLAY FUNCTION EXCEPTION-STATUS
           END-IF
           STOP RUN.
