      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1_3-p1
      *> rules: [2002-GR-8.8.1.3.1.3-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.1.3 p1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SIDRND.
000300 OPTIONS.
000400     ARITHMETIC IS STANDARD.
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01  X PIC V9(31).
000800 01  Y PIC V9(31).
000900 PROCEDURE DIVISION.
001000     COMPUTE X = 2 / 3.
001100     COMPUTE Y = 5 / 9.
001200     DISPLAY X.
001300     DISPLAY Y.
001400     STOP RUN.
