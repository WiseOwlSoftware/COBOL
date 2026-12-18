      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p9
      *> rules: [2002-GR-8.6.3-p9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.3 p9 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBP"
           CALL "SUBP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9 VALUE 0.
       LOCAL-STORAGE SECTION.
       01 LS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       SUB-PARA.
           ADD 1 TO WS-CNT LS-CNT
           DISPLAY "WS=" WS-CNT " LS=" LS-CNT
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
