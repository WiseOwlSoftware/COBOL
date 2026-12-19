      *>--- conformance-case
      *> id: 2002-SR-13_7_5_1_3-2
      *> rules: [2002-SR-13.7.5.1.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.5.1.3 SR2 (Physical subdivisions of a report). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Report groups of type DETAIL are accessed by the
      *> GENERATE statement. The test DISPLAYs W-AMT, an unedited
      *> numeric item, whose device form is the implementor's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENDTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-AMT PIC 9(3) VALUE 0.
       01  W-ED  PIC ZZ9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 55 FOOTING 58.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC ZZ9 SOURCE W-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DTL-USE SECTION.
           USE BEFORE REPORTING DTL.
       DTL-PARA.
           MOVE W-AMT TO W-ED
           DISPLAY "DETAIL " W-ED.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 10 TO W-AMT
           GENERATE DTL
           MOVE 20 TO W-AMT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
