      *>--- conformance-case
      *> id: 2002-SR-13_16_12_2-1
      *> rules: [2002-SR-13.16.12.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.2 SR1 (CODE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X(7) VALUE "CODE OK".
       REPORT SECTION.
       RD  RPT-1
           CODE "A".
       01  DETAIL-LINE TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-1
           GENERATE DETAIL-LINE
           TERMINATE RPT-1
           CLOSE RPT-FILE
           DISPLAY WS-FLAG
           STOP RUN.
