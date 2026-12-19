      *>--- conformance-case
      *> id: 2002-SR-13_7_2-1
      *> rules: [2002-SR-13.7.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.7.2 SR1 (Report section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Suite
      *> rule: never DISPLAY an unedited numeric item. WS-P and WS-L are
      *> PIC 9. SR1: 'The report section may be specified in ... a
      *> program definition.'; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSPROG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X(3) VALUE "NO ".
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DET
           MOVE "YES" TO WS-FLAG
           TERMINATE R1
           CLOSE RPT-FILE
           DISPLAY "GENERATED " WS-FLAG
           DISPLAY "REPORT DONE"
           STOP RUN.
