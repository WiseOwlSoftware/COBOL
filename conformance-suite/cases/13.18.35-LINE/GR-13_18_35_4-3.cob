      *>--- conformance-case
      *> id: GR-13_18_35_4-3
      *> rules: [GR-13.18.35.4-3, 2014-GR-13.18.35.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR3 (LINE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLOVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RPTOUT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(3) VALUE "ABC".
           05  LINE PLUS 0.
               10  COLUMN 5 PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE
           INITIATE RPT
           GENERATE DET
           GENERATE DET
           ADD 2 TO WS-N
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "GENERATE NO OVERLAP"
           ELSE
               DISPLAY "GENERATE EXCEPTION"
           END-IF
           TERMINATE RPT
           CLOSE RFILE
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "TERMINATE NO OVERLAP"
           ELSE
               DISPLAY "TERMINATE EXCEPTION"
           END-IF
           MOVE WS-N TO WS-N-E
           DISPLAY "GROUPS " WS-N-E
           STOP RUN.
