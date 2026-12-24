      *>--- conformance-case
      *> id: GR-14_9_45_4-1
      *> rules: [GR-14.9.45.4-1, DOC-A.4.11-23, 2014-GR-14.9.41.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.45.4 GR1 (SUPPRESS statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.45.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPPTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUPPRPT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99 VALUE 0.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  D1 TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "AAA".
       01  D2 TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1-USE SECTION.
           USE BEFORE REPORTING D1.
       D1-PARA.
           SUPPRESS PRINTING.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE D1
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           GENERATE D2
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           GENERATE D1
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           GENERATE D2
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY WS-LC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
