      *>--- conformance-case
      *> id: 2002-GR-13_16_52_3-3
      *> rules: [2002-GR-13.16.52.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.52.3 GR3 (SUM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: DISPLAY WS-OUT shows an unedited numeric item (PIC
      *> 9(4)). Sum 5+(-2)=3, then +10=13: 'Any algebraic sign of the
      *> addend is taken into account.'; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMADD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT    PIC S9(3) VALUE ZERO.
       01  WS-OUT    PIC -9(4).
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC -ZZ9 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 2.
           05 TOTAL-AMT COLUMN 1 PIC S9(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE 5 TO WS-AMT
           GENERATE DET-LINE
           MOVE -2 TO WS-AMT
           GENERATE DET-LINE
           MOVE TOTAL-AMT TO WS-OUT
           DISPLAY WS-OUT
           MOVE 10 TO WS-AMT
           GENERATE DET-LINE
           MOVE TOTAL-AMT TO WS-OUT
           DISPLAY WS-OUT
           TERMINATE RPT
           CLOSE REPORT-FILE
           STOP RUN.
