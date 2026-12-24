      *>--- conformance-case
      *> id: SR-13_15_3-10
      *> rules: [SR-13.15.3-10, 2014-SR-13.15.2-10]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR10 (Report group description entry). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (corrected against the 2023 text, §2023:13.15.3
      *> SR10) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWCOLOUT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N                PIC 9(3) VALUE 42.
       01  WS-LC               PIC 9(3).
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1    PIC X(5) VALUE "HELLO".
               10  COLUMN 7    PIC 9(3) SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LINE " WS-LC-E
           ADD 1 TO WS-N
           GENERATE DET-LINE
           MOVE LINE-COUNTER OF RPT TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LINE " WS-LC-E
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
