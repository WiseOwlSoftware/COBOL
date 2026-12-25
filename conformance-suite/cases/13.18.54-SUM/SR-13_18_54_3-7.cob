      *>--- conformance-case
      *> id: SR-13_18_54_3-7
      *> rules: [SR-13.18.54.3-7, 2014-FMT-13.18.54.1,
      *>    2014-SR-13.18.54.2-7, GR-13.18.54.4-7]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR7 (SUM clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.54.4 GR7c2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMUPON.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(4) VALUE 0.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DL-A TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(4) SOURCE WS-AMT.
       01  DL-B TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(4) SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05 TOT-A COLUMN 1 PIC 9(4) SUM WS-AMT UPON DL-A IN RPT.
           05 TOT-B COLUMN 10 PIC 9(4) SUM WS-AMT UPON DL-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 10 TO WS-AMT
           GENERATE DL-A
           MOVE 5 TO WS-AMT
           GENERATE DL-B
           MOVE 20 TO WS-AMT
           GENERATE DL-A
           IF TOT-A = 30
               DISPLAY "TOT-A 30"
           ELSE
               DISPLAY "TOT-A OTHER"
           END-IF
           IF TOT-B = 5
               DISPLAY "TOT-B 5"
           ELSE
               DISPLAY "TOT-B OTHER"
           END-IF
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
