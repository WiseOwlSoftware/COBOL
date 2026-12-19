      *>--- conformance-case
      *> id: 2002-GR-13_16_39_3-3
      *> rules: [2002-GR-13.16.39.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.39.3 GR3 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> 2002 VALUE clause takes only an alphanumeric literal for a
      *> numeric-edited item; a numeric literal there is new in 2023
      *> (Annex E.3.3). WS-OUT PIC ZZ9 VALUE 0 is not 2002; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWSUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PWSUMOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS SALES-RPT.
       WORKING-STORAGE SECTION.
       01  WS-DEPT PIC X VALUE SPACE.
       01  WS-AMT  PIC 99 VALUE 0.
       01  WS-FLAG PIC X VALUE "Y".
       01  WS-OUT  PIC ZZ9.
       REPORT SECTION.
       RD  SALES-RPT CONTROL IS WS-DEPT.
       01  DET-LINE TYPE IS DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X SOURCE WS-DEPT.
              10 COLUMN 3 PIC 99 SOURCE WS-AMT.
       01  DEPT-FOOT TYPE IS CONTROL FOOTING WS-DEPT.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X VALUE "T".
              10 DEPT-TOT COLUMN 3 PIC 999 SUM WS-AMT
                 PRESENT WHEN WS-FLAG = "Y".
       PROCEDURE DIVISION.
       DECLARATIVES.
       FOOT-SEC SECTION.
           USE BEFORE REPORTING DEPT-FOOT.
       FOOT-PARA.
           MOVE DEPT-TOT TO WS-OUT
           DISPLAY WS-OUT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE SALES-RPT
           MOVE "A" TO WS-DEPT
           MOVE 10 TO WS-AMT
           GENERATE DET-LINE
           MOVE 20 TO WS-AMT
           GENERATE DET-LINE
           MOVE "N" TO WS-FLAG
           MOVE "B" TO WS-DEPT
           MOVE 5 TO WS-AMT
           GENERATE DET-LINE
           MOVE "Y" TO WS-FLAG
           MOVE "C" TO WS-DEPT
           MOVE 7 TO WS-AMT
           GENERATE DET-LINE
           TERMINATE SALES-RPT
           CLOSE RPT-FILE
           STOP RUN.
