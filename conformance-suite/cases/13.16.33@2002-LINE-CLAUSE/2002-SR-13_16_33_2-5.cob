      *>--- conformance-case
      *> id: 2002-SR-13_16_33_2-5
      *> rules: [2002-SR-13.16.33.2-5]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.2 SR5 (LINE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: SR5:
      *> 'If the report is not divided into pages, all its LINE clauses
      *> shall be relative.' The RD has no PAGE clause and both LINE
      *> clauses are relative, which the rule permits; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N     PIC 9(3) VALUE 0.
       01  WS-COUNT PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9(3) SOURCE IS WS-N.
       01  TRL TYPE IS REPORT FOOTING LINE NUMBER IS PLUS 2.
           05  COLUMN NUMBER IS 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE BEFORE REPORTING DET.
       D-PARA.
           ADD 1 TO WS-COUNT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           PERFORM 3 TIMES
               ADD 1 TO WS-N
               GENERATE DET
           END-PERFORM
           TERMINATE RPT
           CLOSE RPT-FILE
           IF WS-COUNT = 3
               DISPLAY "COUNT OK"
           ELSE
               DISPLAY "COUNT BAD"
           END-IF
           IF WS-N = 3
               DISPLAY "N OK"
           ELSE
               DISPLAY "N BAD"
           END-IF
           STOP RUN.
