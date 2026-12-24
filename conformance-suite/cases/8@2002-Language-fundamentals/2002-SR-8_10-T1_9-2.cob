      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_9-2
      *> rules: [2002-SR-8.10-T1.9, 2014-SR-8.10-T1.12]
      *> accept: [2002, 2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 9 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPF ASSIGN TO "sr810t19.txt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT BACKF ASSIGN TO "sr810t19.txt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD REPF REPORT IS R1.
       FD BACKF.
       01 BACK-REC PIC X.
       WORKING-STORAGE SECTION.
       01 CENTER PIC X(5) VALUE "ABCDE".
       01 LINE-1 PIC X(12).
       01 N PIC 99.
       REPORT SECTION.
       RD R1 PAGE LIMIT 10 LINES.
       01 DL TYPE DETAIL LINE 1.
          05 COLUMN CENTER 10 PIC X(5) SOURCE CENTER.
       PROCEDURE DIVISION.
           OPEN OUTPUT REPF
           INITIATE R1
           GENERATE DL
           TERMINATE R1
           CLOSE REPF
           OPEN INPUT BACKF
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 12
               READ BACKF
               MOVE BACK-REC TO LINE-1(N:1)
           END-PERFORM
           DISPLAY "[" LINE-1 "]"
           CLOSE BACKF
           DISPLAY CENTER
           STOP RUN.
