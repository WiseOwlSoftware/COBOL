      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-15
      *> rules: [2002-SR-13.16.55.2-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR15 (TYPE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> "Each report description shall include at least one body
      *> group." RD RPT holds a DETAIL; the expected lines are right,
      *> but DISPLAY WS-COUNT shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BODYGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME   PIC X(5) VALUE "ALPHA".
       01  WS-COUNT  PIC 9 VALUE 0.
       01  WS-COUNT-ED PIC Z VALUE ZERO.
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) SOURCE WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           PERFORM 3 TIMES
               GENERATE DET-LINE
               ADD 1 TO WS-COUNT
           END-PERFORM
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-COUNT TO WS-COUNT-ED
           DISPLAY "DETAIL BODY GROUP ACCEPTED"
           DISPLAY "GENERATED " WS-COUNT-ED
           STOP RUN.
