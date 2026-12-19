      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-9
      *> rules: [2002-SR-13.16.55.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR9 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: VALUE
      *> 0 on numeric-edited WS-ED: the 2002 VALUE clause wants a
      *> nonnumeric literal for a numeric-edited item, and both
      *> compilers reject it. RH/DE/RF abbreviate REPORT
      *> HEADING/DETAIL/REPORT FOOTING; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEABBR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(4) VALUE 0.
       01  WS-ED  PIC Z(3)9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15
           FOOTING 18.
       01  RPT-HEAD TYPE RH LINE 1.
           05 COLUMN 1 PIC X(10) VALUE "SALES REPT".
       01  RPT-DET TYPE DE LINE PLUS 1.
           05 COLUMN 1 PIC 9(4) SOURCE WS-AMT.
       01  RPT-FOOT TYPE RF LINE 19.
           05 TOTAL-AMT COLUMN 1 PIC 9(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-SEC SECTION.
           USE BEFORE REPORTING RPT-HEAD.
       RH-PARA.
           DISPLAY "RH PRINTED".
       RF-SEC SECTION.
           USE BEFORE REPORTING RPT-FOOT.
       RF-PARA.
           MOVE TOTAL-AMT TO WS-ED
           DISPLAY "RF TOTAL " WS-ED.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           MOVE 12 TO WS-AMT
           GENERATE RPT-DET
           MOVE 30 TO WS-AMT
           GENERATE RPT-DET
           DISPLAY "DETAILS DONE"
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "END"
           STOP RUN.
