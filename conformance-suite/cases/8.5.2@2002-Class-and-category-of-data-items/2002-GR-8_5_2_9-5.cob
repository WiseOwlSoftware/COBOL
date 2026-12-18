      *>--- conformance-case
      *> id: 2002-GR-8_5_2_9-5
      *> rules: [2002-GR-8.5.2.9-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.9 GR5 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCCAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W                PIC 99.
       01  ED               PIC ZZ9.
       REPORT SECTION.
       RD  RPT.
       01  DETL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1      PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           COMPUTE W = PAGE-COUNTER + 41
           DISPLAY W
           MOVE PAGE-COUNTER TO ED
           DISPLAY ED
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
