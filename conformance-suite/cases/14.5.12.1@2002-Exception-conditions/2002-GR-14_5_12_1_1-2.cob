      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_1-2
      *> rules: [2002-GR-14.5.12.1.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.1 GR2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 >>TURN EC-ALL CHECKING ON
000200 IDENTIFICATION DIVISION.
000300 PROGRAM-ID. MAINP.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01 T.
000700    05 E PIC X OCCURS 3 TIMES.
000800 01 I PIC 9 VALUE 5.
000900 PROCEDURE DIVISION.
001000     DISPLAY "BEFORE"
001100     MOVE "A" TO E (I)
001200     DISPLAY "AFTER"
001300     STOP RUN.
001400 END PROGRAM MAINP.
