      *>--- conformance-case
      *> id: GR-13_18_41_4-3
      *> rules: [GR-13.18.41.4-3, DOC-A.4.11-14]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.41.4 GR3 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.41.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWSUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC X VALUE "A".
       01  WS-AMT  PIC 9(4) VALUE 0.
       01  WS-SHOW PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT CONTROLS ARE WS-KEY
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X SOURCE WS-KEY.
               05  COLUMN 3 PIC 9(4) SOURCE WS-AMT.
       01  CFK TYPE CONTROL FOOTING WS-KEY.
           03  LINE PLUS 1 PRESENT WHEN WS-SHOW = "Y".
               05  CF-TOT COLUMN 1 PIC 9(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           MOVE 1 TO WS-AMT
           GENERATE DET
           MOVE 2 TO WS-AMT
           GENERATE DET
           IF CF-TOT = 3
               DISPLAY "BEFORE BREAK 3"
           ELSE
               DISPLAY "BEFORE BREAK OTHER"
           END-IF
           MOVE "B" TO WS-KEY
           MOVE 4 TO WS-AMT
           GENERATE DET
           IF CF-TOT = 7
               DISPLAY "NOT RESET"
           ELSE
               DISPLAY "RESET"
           END-IF
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
