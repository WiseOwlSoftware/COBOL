      *>--- conformance-case
      *> id: 1985-GR-X_5_4_4-2
      *> rules: [1985-GR-X.5.4.4-2, 2014-GR-14.9.27.3-10,
      *>    1985-GR-VI.6.21.4-12, 2002-GR-14.8.27.3-10,
      *>    2014-GR-14.9.13.3-6, 2002-GR-14.8.13.3-6]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:X.5.4.4 GR2 (THE EXIT PROGRAM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       01  WS-X-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBP" USING WS-X.
           MOVE WS-X TO WS-X-E
           DISPLAY "BACK " WS-X-E.
           CALL "SUBP" USING WS-X.
           MOVE WS-X TO WS-X-E
           DISPLAY "BACK " WS-X-E.
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-CNT PIC 9 VALUE 0.
       01  W-CNT-E PIC X.
       LINKAGE SECTION.
       01  L-X PIC 9.
       PROCEDURE DIVISION USING L-X.
       S-MAIN.
           ADD 1 TO W-CNT.
           MOVE W-CNT TO L-X.
           IF W-CNT = 1
               PERFORM S-P1
               DISPLAY "NOT REACHED".
       S-P1.
           MOVE W-CNT TO W-CNT-E
           DISPLAY "IN SUB " W-CNT-E.
           IF W-CNT = 1
               EXIT PROGRAM.
       S-P2.
           DISPLAY "PAST S-P1".
       S-P3.
           EXIT PROGRAM.
       END PROGRAM SUBP.
