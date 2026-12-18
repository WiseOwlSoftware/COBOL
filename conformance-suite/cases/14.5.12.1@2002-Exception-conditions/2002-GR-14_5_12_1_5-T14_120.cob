      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_120
      *> rules: [2002-GR-14.5.12.1.5-T14.120]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 120 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-VALIDATE-CONTENT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-CODE         PIC X.
               88  CODE-OK     VALUE "A" "B".
       01  WS-STEP             PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Z" TO WS-CODE
           MOVE 1 TO WS-STEP
           VALIDATE WS-REC
           MOVE 2 TO WS-STEP
           DISPLAY "AFTER VALIDATE STEP " WS-STEP
           DISPLAY "CODE " WS-CODE
           STOP RUN.
