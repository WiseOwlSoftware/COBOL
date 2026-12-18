      *>--- conformance-case
      *> id: 2002-SR-13_13_2-3
      *> rules: [2002-SR-13.13.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.2 SR3 (Report group description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWLVL.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 999.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL.
           05 LINE PLUS 1.
              49 DV COLUMN 1 PIC 999 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 10 TO WS-N
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
