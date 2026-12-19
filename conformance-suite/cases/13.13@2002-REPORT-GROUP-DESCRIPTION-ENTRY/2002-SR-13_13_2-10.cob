      *>--- conformance-case
      *> id: 2002-SR-13_13_2-10
      *> rules: [2002-SR-13.13.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR10 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: SR10: every elementary entry with a COLUMN clause
      *> shall also contain either a SOURCE, VALUE or SUM clause. The
      *> test is valid, but it DISPLAYs unedited numeric WS-CNT; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCOL2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWCOLRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(4) VALUE 0.
       01  WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-ED PIC Z.
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "ITEM".
           05  COLUMN 6 PIC 9(4) SOURCE WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RPT-DECL SECTION.
           USE BEFORE REPORTING DET-LINE.
       RPT-DECL-PARA.
           ADD 1 TO WS-CNT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO WS-N
           GENERATE DET-LINE
           MOVE 2 TO WS-N
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           MOVE WS-CNT TO WS-CNT-ED
           DISPLAY "LINES " WS-CNT-ED
           STOP RUN.
