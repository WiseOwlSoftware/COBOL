      *>--- conformance-case
      *> id: 2002-SR-14_8_15_2-3
      *> rules: [2002-SR-14.8.15.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.15.2 SR3 (GENERATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE IS GLOBAL
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-AMT IS GLOBAL PIC 9(3) VALUE 0.
       REPORT SECTION.
       RD  RPT IS GLOBAL
           PAGE LIMIT IS 60 LINES.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE W-AMT.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 5 TO W-AMT
           CALL "INNERP"
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           GENERATE DET-LINE
           DISPLAY "GENERATED"
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
