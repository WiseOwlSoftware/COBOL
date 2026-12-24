      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_49-2
      *> rules: [2002-SR-8.10-T1.49, 2014-SR-8.10-T1.67]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 49 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D49.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "sr810t149.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 STEP PIC 9 VALUE 7.
       REPORT SECTION.
       RD R1 PAGE LIMIT 10 LINES.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 30 PIC 9 SOURCE STEP OCCURS 3 TIMES STEP 2.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DL
           TERMINATE R1
           CLOSE PRT
           DISPLAY STEP
           STOP RUN.
