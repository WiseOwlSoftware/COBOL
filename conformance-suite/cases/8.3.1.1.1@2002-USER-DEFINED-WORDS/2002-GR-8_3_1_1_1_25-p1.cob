      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_25-p1
      *> rules: [2002-GR-8.3.1.1.1.25-p1, 2014-GR-8.3.1.1.1.25-p1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.25 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Suite portability rule: never DISPLAY an unedited numeric item.
      *> WS-LC is PIC 9 and is DISPLAYed directly; it must be MOVEd to a
      *> numeric-edited item first; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTNAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RPTOUT1".
           SELECT F2 ASSIGN TO "RPTOUT2".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           REPORT IS R-ONE.
       FD  F2
           REPORT IS R-TWO.
       WORKING-STORAGE SECTION.
       01  WS-LC  PIC Z9.
       REPORT SECTION.
       RD  R-ONE.
       01  D-ONE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "ONE".
       RD  R-TWO.
       01  D-TWO TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2
           INITIATE R-ONE R-TWO
           GENERATE D-ONE
           GENERATE D-ONE
           MOVE LINE-COUNTER OF R-ONE TO WS-LC
           DISPLAY "R1 " WS-LC
           MOVE LINE-COUNTER OF R-TWO TO WS-LC
           DISPLAY "R2 " WS-LC
           TERMINATE R-ONE R-TWO
           CLOSE F1 F2
           STOP RUN.
