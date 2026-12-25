      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_1
      *> rules: [2002-SR-8.10-T1.1, 2014-SR-8.10-T1.1, 2014-GR-8.10-p1,
      *>    2002-GR-8.10-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 1 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ARITHOPT.
000300 OPTIONS.
000400     ARITHMETIC IS STANDARD.
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01  ARITHMETIC PIC 9.
       01  ARITHMETIC-E PIC X.
000800 PROCEDURE DIVISION.
000900     COMPUTE ARITHMETIC = 2 + 3
           MOVE ARITHMETIC TO ARITHMETIC-E
001000     DISPLAY ARITHMETIC-E
001100     STOP RUN.
