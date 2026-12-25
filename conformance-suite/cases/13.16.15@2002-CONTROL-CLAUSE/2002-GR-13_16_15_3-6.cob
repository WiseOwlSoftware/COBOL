      *>--- conformance-case
      *> id: 2002-GR-13_16_15_3-6
      *> rules: [2002-GR-13.16.15.3-6, 2014-SR-13.18.16.2-1,
      *>    2002-SR-13.16.15.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.15.3 GR6 (CONTROL clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Breaks the portability rules: DISPLAY "FOOTINGS " CF-COUNT
      *> shows CF-COUNT PIC 9, an unedited numeric item. The data must
      *> be MOVEd to a numeric-edited item and that DISPLAYed; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  CTL-GRP.
           05  CTL-KEY        PIC X VALUE SPACE.
       01  CF-COUNT           PIC 9 VALUE 0.
       01  CF-EDIT            PIC Z.
       REPORT SECTION.
       RD  RPT
           CONTROL IS CTL-GRP
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X SOURCE CTL-KEY.
       01  CF-GRP TYPE IS CONTROL FOOTING CTL-GRP LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-GRP.
       CF-PARA.
           ADD 1 TO CF-COUNT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO CTL-KEY
           GENERATE DET
           MOVE "A" TO CTL-KEY
           GENERATE DET
           MOVE "B" TO CTL-KEY
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE CF-COUNT TO CF-EDIT
           DISPLAY "FOOTINGS " CF-EDIT
           STOP RUN.
