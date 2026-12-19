      *>--- conformance-case
      *> id: 2002-GR-B_1-p2
      *> rules: [2002-GR-B.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:B.1 p2 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> the review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: Portability: DISPLAY of
      *> unedited numeric WS-A is barred. B.1 p2 ('A short header ... A
      *> cross-reference is provided for all items') describes the annex
      *> only; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. B1TEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC 9(3) VALUE 123.
000600 01 WS-E PIC ZZ9.
000700 01 WS-B PIC X(4) VALUE "ABCD".
000800 PROCEDURE DIVISION.
000900     MOVE WS-A TO WS-E
001000     DISPLAY "VALUE " WS-E
001100     DISPLAY WS-B
001200     STOP RUN.
