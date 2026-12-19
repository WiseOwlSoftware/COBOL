      *>--- conformance-case
      *> id: 2002-SR-13_12_2-2
      *> rules: [2002-SR-13.12.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.12.2 SR2 (Report description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 13.12.2 SR2: "The clauses that follow report-name-1 may appear
      *> in any order." The test DISPLAYs unedited numeric items WS-PC
      *> and WS-LC, which breaks the suite's portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDORDER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-TXT     PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES
               HEADING IS 1
               FIRST DETAIL IS 3
               LAST DETAIL IS 15
           CONTROL IS FINAL.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) SOURCE WS-TXT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           IF PAGE-COUNTER OF RPT = 1
               DISPLAY "PAGE 1"
           ELSE
               DISPLAY "PAGE BAD"
           END-IF
           IF LINE-COUNTER OF RPT = 0
               DISPLAY "LINE 0"
           ELSE
               DISPLAY "LINE BAD"
           END-IF
           GENERATE DL
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "DONE"
           STOP RUN.
