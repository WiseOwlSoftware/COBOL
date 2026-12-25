      *>--- conformance-case
      *> id: 2002-SR-8_4_1_2_2-8
      *> rules: [2002-SR-8.4.1.2.2-8, 2014-SR-8.4.1.1.2-10,
      *>    2014-SR-8.4.1.2.2-8, SR-8.4.2.3.3-8, 2002-SR-8.4.1.1.2-8,
      *>    SR-8.4.2.2.3-10]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.2.2 SR8 (Subscripts). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:8.4.2.3.3 SR8 is the same rule. Fails if a data item is
      *> refused as a subscript in the report section, or a report
      *> counter in the procedure division.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RFILE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  TBL-VALS.
           05 FILLER PIC X(3) VALUE "ONE".
           05 FILLER PIC X(3) VALUE "TWO".
       01  TBL REDEFINES TBL-VALS.
           05 ELEM PIC X(3) OCCURS 2.
       01  WS-I PIC 9 VALUE 2.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) SOURCE ELEM(WS-I).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           DISPLAY ELEM(PAGE-COUNTER)
           GENERATE DET
           DISPLAY ELEM(WS-I)
           TERMINATE RPT
           CLOSE RFILE
           STOP RUN.
