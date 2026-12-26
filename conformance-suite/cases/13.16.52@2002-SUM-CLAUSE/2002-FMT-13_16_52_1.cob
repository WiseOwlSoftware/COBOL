      *>--- conformance-case
      *> id: 2002-FMT-13_16_52_1
      *> rules: [FMT-13.18.54.2, 2002-FMT-13.16.52.1,
      *>    2002-SR-13.16.52.2-1, 2014-SR-13.18.54.2-1,
      *>    SR-13.18.54.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.1 (SUM clause). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: GR5: the
      *> data-name is the name of the sum counter, which GR1 says is
      *> signed. DISPLAY TOT1 shows a signed unedited numeric item,
      *> whose device form is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.54.2 keeps SUM OF with an identifier and with an
      *> arithmetic expression, each UPON a detail. Fails if a form is
      *> refused or adds another value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUMRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-AMT PIC 9(3).
       01  E-TOT PIC Z(4)9.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES.
       01  DETL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE W-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 2.
           05 TOT1 COLUMN 1 PIC 9(5)
              SUM OF W-AMT UPON DETL.
           05 TOT2 COLUMN 10 PIC 9(5)
              SUM OF W-AMT * 2 UPON DETL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 10 TO W-AMT
           GENERATE DETL
           MOVE 20 TO W-AMT
           GENERATE DETL
           MOVE 30 TO W-AMT
           GENERATE DETL
           MOVE TOT1 TO E-TOT
           DISPLAY E-TOT
           MOVE TOT2 TO E-TOT
           DISPLAY E-TOT
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
