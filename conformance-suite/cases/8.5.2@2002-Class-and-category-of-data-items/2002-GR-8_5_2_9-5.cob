      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-5
      *> rules: [2002-GR-8.5.2.9-5, 2014-GR-8.5.2.10-5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.9 GR5 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: INITIATE sets PAGE-COUNTER
      *> to 1, and as a numeric item (8.5.2.9 GR5) it serves in COMPUTE.
      *> But the test DISPLAYs W, an unedited numeric item, which breaks
      *> the suite's portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCCAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W                PIC 99.
       01  WE               PIC Z9.
       01  ED               PIC ZZ9.
       REPORT SECTION.
       RD  RPT.
       01  DETL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1      PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           COMPUTE W = PAGE-COUNTER + 41
           MOVE W TO WE
           DISPLAY WE
           MOVE PAGE-COUNTER TO ED
           DISPLAY ED
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
