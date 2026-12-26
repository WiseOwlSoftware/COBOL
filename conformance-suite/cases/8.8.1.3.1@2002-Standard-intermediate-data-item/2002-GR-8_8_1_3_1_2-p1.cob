      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1_2-p1
      *> rules: [2002-GR-8.8.1.3.1.2-p1, 2014-GR-8.8.1.3.1.2-p1, 2002-GR-8.8.1.3.1-p1,
      *>    2002-GR-8.8.1.3.5-p1, 2014-GR-8.8.1.3.5-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.1.2 p1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Normalized significand keeps 32 significant digits:
      *> 1/3000000*1000000 = .333...(32 threes), rounded to 31 when
      *> moved, gives 31 threes in R; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDINT.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC V9(31).
       01 E    PIC .9(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = 1 / 3000000 * 1000000
           MOVE R TO E
           DISPLAY E
           STOP RUN.
