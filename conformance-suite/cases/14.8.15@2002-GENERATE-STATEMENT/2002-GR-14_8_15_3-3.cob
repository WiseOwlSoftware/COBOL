      *>--- conformance-case
      *> id: 2002-GR-14_8_15_3-3
      *> rules: [2002-GR-14.8.15.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.15.3 GR3 (GENERATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR3:
      *> each GENERATE saves and compares control items; the break at
      *> the 3rd GENERATE prints CF (WS-N=3), TERMINATE prints the final
      *> CF (WS-N=5). DISPLAY of numeric WS-N is not portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X VALUE SPACE.
       01  WS-N   PIC 9 VALUE 0.
       01  WS-NE  PIC Z VALUE ZERO.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X SOURCE WS-KEY.
       01  CTL-FOOT TYPE IS CONTROL FOOTING WS-KEY.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CTL-FOOT.
       CF-PARA.
           MOVE WS-N TO WS-NE
           DISPLAY "CF AFTER " WS-NE.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "A" TO WS-KEY
           PERFORM DO-GEN
           PERFORM DO-GEN
           MOVE "B" TO WS-KEY
           PERFORM DO-GEN
           PERFORM DO-GEN
           PERFORM DO-GEN
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
       DO-GEN.
           ADD 1 TO WS-N
           GENERATE DET.
