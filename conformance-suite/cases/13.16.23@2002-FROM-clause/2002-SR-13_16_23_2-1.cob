      *>--- conformance-case
      *> id: 2002-SR-13_16_23_2-1
      *> rules: [2002-SR-13.16.23.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.23.2 SR1 (FROM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FROMTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "FROMRPT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
