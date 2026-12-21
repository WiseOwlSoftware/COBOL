      *>--- conformance-case
      *> id: 2002-GR-13_16_12_3-1
      *> rules: [2002-GR-13.16.12.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.12.3 GR1 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR1: literal-1 or identifier-1 is automatically placed in the
      *> first characters of each logical record written to the report
      *> file for this report; what the text leaves to the implementor,
      *> which this test does not show: Report lines go out by WRITE
      *> with ADVANCING. The 2002 text does not define how vertical
      *> positioning is stored in a sequential file, so reading the
      *> report file back through a second FD yields implementor-chosen
      *> records; by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> No RECORD clause: the report writer logical record structure
      *> is the implementor's (§2002:13.3.4.3 GR4), so an explicit size
      *> may not hold it; a report file needs no RECORD clause
      *> (§2002:13.16.41.2 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODETST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "CODEOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT
           CODE "AB".
       01  DTL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) SOURCE WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "CODE ACCEPTED"
           STOP RUN.
