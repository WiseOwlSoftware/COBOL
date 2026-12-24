      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_37-2
      *> rules: [2002-SR-8.10-T1.37, 2014-SR-8.10-T1.49]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 37 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.10 Table 1 row 37: NUMBERS is a keyword in the COLUMN and
      *> LINE clauses and a user-defined word elsewhere.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D37.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "sr810t137.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 NUMBERS PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD R1 PAGE LIMIT 20 LINES.
       01 DET TYPE DETAIL LINE NUMBERS ARE PLUS 1.
          05 COLUMN NUMBERS ARE 1 6 PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPTF
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE RPTF
           DISPLAY NUMBERS
           STOP RUN.
