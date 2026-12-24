      *>--- conformance-case
      *> id: 2002-SR-13_7_5_1_3-p3-2
      *> rules: [2002-SR-13.7.5.1.3-p3, 2014-SR-13.8.5.1.3-p3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.7.5.1.3 p3 (Physical subdivisions of a report). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Report items shall not be referred to by procedure
      *> division statements except listed cases: "Sum counters may be
      *> inspected or altered in the procedure division." R-NAME is no
      *> sum counter; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTFN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NUM  PIC 999 VALUE 123.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 R-NUM  COLUMN 1 PIC 999 SOURCE WS-NUM.
       01  TOTAL-LINE TYPE IS CONTROL FOOTING FINAL
           LINE NUMBER IS PLUS 1.
           05 R-TOTAL COLUMN 1 PIC 9(5) SUM R-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           IF FUNCTION LENGTH (R-TOTAL) = 5
               DISPLAY "TOTAL LENGTH 5"
           ELSE
               DISPLAY "TOTAL LENGTH WRONG"
           END-IF
           IF FUNCTION INTEGER (R-TOTAL) = 123
               DISPLAY "TOTAL 123"
           ELSE
               DISPLAY "TOTAL WRONG"
           END-IF
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
