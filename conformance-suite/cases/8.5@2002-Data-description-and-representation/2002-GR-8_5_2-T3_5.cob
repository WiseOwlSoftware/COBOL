      *>--- conformance-case
      *> id: 2002-GR-8_5_2-T3_5
      *> rules: [2002-GR-8.5.2-T3.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2 Table 3 row 5 (Data description and
      *> representation). An output test: the program must translate and
      *> run at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NATCLS.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-ED  PIC ZZ9.99 USAGE NATIONAL.
000600 PROCEDURE DIVISION.
000700     MOVE 12.5 TO WS-ED
000800     IF WS-ED (2:2) = N"12"
000900         DISPLAY "EQUAL"
001000     ELSE
001100         DISPLAY "NOT EQUAL"
001200     END-IF
001300     STOP RUN.
