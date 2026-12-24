      *>--- conformance-case
      *> id: 2002-SR-13_16_51_2-6
      *> rules: [2002-SR-13.16.51.2-6, 2014-GR-13.15.3-3]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:13.16.51.2 SR6 (SOURCE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCMULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SRCMULT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 8 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-A                 PIC X(2) VALUE "AA".
       01  W-B                 PIC X(2) VALUE "BB".
       01  W-C                 PIC X(2) VALUE "CC".
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 4 7 PIC X(2) SOURCE W-A W-B W-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "END"
           STOP RUN.
