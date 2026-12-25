      *>--- conformance-case
      *> id: 2002-GR-13_16_12_3-3
      *> rules: [2002-GR-13.16.12.3-3, 2014-FMT-13.18.12.1,
      *>    2002-FMT-13.16.12.1]
      *> accept: [2002, 2014]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.12.3 GR3 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR3: identifier-1 is evaluated at the start of the processing
      *> for each body group; GR1: placed in the first characters of
      *> each logical record written to the report file; what the text
      *> leaves to the implementor, which this test does not show: The
      *> CODE value can be seen only by reading the report file back as
      *> another file. How report lines, advancing and record lengths
      *> are laid out in the physical file is left to the implementor,
      *> so the read-back is not portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODEEVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-CODE             PIC XX VALUE "Q1".
       REPORT SECTION.
       RD  RPT
           CODE WS-CODE.
       01  DTL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 10 PIC X(3) VALUE "DTL".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           MOVE "Q1" TO WS-CODE
           GENERATE DTL
           MOVE "Q2" TO WS-CODE
           GENERATE DTL
           TERMINATE RPT
           CLOSE RFILE
           DISPLAY "REPORT WRITTEN"
           STOP RUN.
