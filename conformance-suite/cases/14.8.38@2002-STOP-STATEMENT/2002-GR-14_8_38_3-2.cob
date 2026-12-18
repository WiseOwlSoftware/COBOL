      *>--- conformance-case
      *> id: 2002-GR-14_8_38_3-2
      *> rules: [2002-GR-14.8.38.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.3 GR2 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STOPERR.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-COUNT PIC 9 VALUE 0.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     ADD 1 TO WS-COUNT
000900     DISPLAY "BEFORE STOP " WS-COUNT
001000     STOP RUN WITH ERROR STATUS 1.
001100 OTHER-PARA.
001200     DISPLAY "NOT REACHED".
