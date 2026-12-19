      *>--- conformance-case
      *> id: SR-7_3_15_3-1
      *> rules: [SR-7.3.15.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.15.3 SR1 (FLAG-14 directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FLAG14T.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-X PIC 9 VALUE 0.
       01  WS-X-E PIC X.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     MOVE 1 TO WS-X
000900     >>FLAG-14 OFF
001000     ADD 1 TO WS-X
           MOVE WS-X TO WS-X-E
001100     DISPLAY WS-X-E
001200     DISPLAY "DONE"
001300     STOP RUN.
