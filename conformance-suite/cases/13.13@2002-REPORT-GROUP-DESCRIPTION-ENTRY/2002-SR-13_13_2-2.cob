      *>--- conformance-case
      *> id: 2002-SR-13_13_2-2
      *> rules: [2002-SR-13.13.2-2, 2014-SR-13.15.2-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.13.2 SR2 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Entry-name clause shall immediately follow the
      *> level-number; all other clauses may be written in any order.
      *> The program is valid, but it DISPLAYs unedited numeric WS-AMT;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 0.
       01  WS-ED  PIC ZZ9.
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE LINE PLUS 1 TYPE IS DETAIL.
           05 DET-AMT SOURCE WS-AMT PIC 9(3) COLUMN 1.
           05 COLUMN 6 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DET-SEC SECTION.
           USE BEFORE REPORTING DET-LINE.
       DET-PARA.
           MOVE WS-AMT TO WS-ED
           DISPLAY "DET " WS-ED.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 10 TO WS-AMT
           GENERATE DET-LINE
           MOVE 20 TO WS-AMT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
