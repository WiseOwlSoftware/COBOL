      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-5
      *> rules: [2002-SR-13.16.14.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.2 SR5 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLRULE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(2) VALUE "XY".
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE DETAIL LINE PLUS 1.
           05 COLUMN NUMBER IS 3 PIC X(3) VALUE "ABC".
           05 COLUMNS 10 PIC X(2) SOURCE WS-X.
           05 COLS 15 PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "COLUMNS WITHOUT IS ACCEPTED"
           STOP RUN.
