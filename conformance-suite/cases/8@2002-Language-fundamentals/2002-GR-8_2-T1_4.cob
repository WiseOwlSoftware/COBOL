      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_4
      *> rules: [2002-GR-8.2-T1.4]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 Table 1 row 4 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LCMON.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 AMT    PIC 9(4)V99 VALUE 1234.50.
000600 01 AMT-E  PIC $$,$$9.99.
000700 PROCEDURE DIVISION.
000800     SET LOCALE LC_MONETARY TO SYSTEM-DEFAULT
000900     MOVE AMT TO AMT-E
001000     DISPLAY "MONEY " AMT-E
001100     STOP RUN.
