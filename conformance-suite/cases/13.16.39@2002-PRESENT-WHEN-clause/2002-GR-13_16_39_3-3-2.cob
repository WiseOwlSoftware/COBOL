      *>--- conformance-case
      *> id: 2002-GR-13_16_39_3-3-2
      *> rules: [2002-GR-13.16.39.3-3, 2014-GR-13.18.41.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.3 GR3 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWARR.
      *> 2002 13.16.39.3 GR3 a), b), e): two absolute LINE 6 entries,
      *> each subject to a different PRESENT WHEN clause, and two
      *> items at COLUMN 1 in one line, each subject to a different
      *> PRESENT WHEN clause. The group is legal (13.16.33 SR a/b) and
      *> each GENERATE positions its first PRESENT line at line 6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PWARROUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS R.
       WORKING-STORAGE SECTION.
       01  SW     PIC 9 VALUE 0.
       01  SW2    PIC 9 VALUE 0.
       01  ED     PIC Z9.
       01  EP     PIC Z9.
       REPORT SECTION.
       RD  R PAGE LIMIT 20 LINES HEADING 1
           FIRST DETAIL 2 LAST DETAIL 18.
       01  DET TYPE DETAIL.
           03  LINE 6 PRESENT WHEN SW = 1.
               05  COLUMN 1 PIC X(3) VALUE "ONE".
           03  LINE 6 PRESENT WHEN SW = 2.
               05  COLUMN 1 PIC X(3) VALUE "TWO"
                   PRESENT WHEN SW2 = 1.
               05  COLUMN 1 PIC X(3) VALUE "TWX"
                   PRESENT WHEN SW2 = 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R
           MOVE 1 TO SW
           GENERATE DET
           MOVE LINE-COUNTER TO ED
           MOVE PAGE-COUNTER TO EP
           DISPLAY ED " " EP
           MOVE 2 TO SW
           MOVE 1 TO SW2
           GENERATE DET
           MOVE LINE-COUNTER TO ED
           MOVE PAGE-COUNTER TO EP
           DISPLAY ED " " EP
           MOVE 2 TO SW2
           GENERATE DET
           MOVE LINE-COUNTER TO ED
           MOVE PAGE-COUNTER TO EP
           DISPLAY ED " " EP
           TERMINATE R
           CLOSE RPT-FILE
           STOP RUN.
