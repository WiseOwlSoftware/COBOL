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
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> test DISPLAYs unedited numeric items WS-CNT and LS-CNT, which
      *> the suite's portability rules forbid; the 8.6.3 p4/p6 counts
      *> must be MOVEd to numeric-edited items; by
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
       01 WS-E   PIC Z.
       01 LS-E   PIC Z.
       LOCAL-STORAGE SECTION.
       01 LS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       SUB-PARA.
           ADD 1 TO WS-CNT LS-CNT
           MOVE WS-CNT TO WS-E
           MOVE LS-CNT TO LS-E
           DISPLAY "WS=" WS-E " LS=" LS-E
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
