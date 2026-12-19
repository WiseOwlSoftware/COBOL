      *>--- conformance-case
      *> id: SR-13_15_3-15
      *> rules: [SR-13.15.3-15]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.15.3 SR15 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text, §2023:13.15.3
      *> SR15) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBWZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N   PIC 999 VALUE 0.
       01  WS-S   PIC XX VALUE "AB".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 3 PIC 999 SOURCE WS-N BLANK WHEN ZERO.
           05 COLUMN 7 PIC X(5) SOURCE WS-S JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "OK"
           STOP RUN.
