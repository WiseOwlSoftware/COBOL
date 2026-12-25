      *>--- conformance-case
      *> id: 2002-GR-14_8_5_3-12
      *> rules: [2002-GR-14.8.5.3-12, 2014-GR-14.9.5.3-12,
      *>    GR-14.9.5.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.5.3 GR12 (CANCEL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 8.
       01 WS-PROG.
          05 WS-CH PIC X OCCURS 0 TO 8 TIMES DEPENDING ON WS-N.
       PROCEDURE DIVISION.
           MOVE "SUBPROG" TO WS-PROG
           CALL "SUBPROG"
           MOVE 0 TO WS-N
           CANCEL WS-PROG
           CALL "SUBPROG"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "COUNT " WS-COUNT-E
           GOBACK.
       END PROGRAM SUBPROG.
