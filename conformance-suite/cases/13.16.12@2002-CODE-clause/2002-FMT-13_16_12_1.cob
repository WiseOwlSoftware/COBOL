      *>--- conformance-case
      *> id: 2002-FMT-13_16_12_1
      *> rules: [2002-FMT-13.16.12.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.1 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: CODE
      *> IS literal-1/identifier-1 is the form 13.16.12.1 permits; the
      *> test uses it validly, but it DISPLAYs WS-N, an unedited numeric
      *> item, which breaks the suite's portability rules; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "CODERPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT-A.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC XX VALUE "AB".
       01  WS-DONE PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT-A CODE IS WS-CODE.
       01  DETL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-A
           GENERATE DETL
           TERMINATE RPT-A
           CLOSE RPT-FILE
           MOVE "Y" TO WS-DONE
           DISPLAY "CODE " WS-CODE
           DISPLAY "DONE " WS-DONE
           STOP RUN.
