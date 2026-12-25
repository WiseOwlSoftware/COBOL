      *>--- conformance-case
      *> id: 2002-GR-14_8_25_3-3
      *> rules: [2002-GR-14.8.25.3-3, 2002-FMT-14.8.25.1,
      *>    2014-GR-14.9.25.3-3]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.25.3 GR3 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.25.3 GR3: under standard arithmetic the product
      *> equals the result of (multiplier * multiplicand).
      *> §2002:8.8.1.3.4: "the exact product truncated to 32
      *> significant digits"; §2002:8.8.1.3.1.3 situation 3: the
      *> standard intermediate is rounded to 31 digits when moved to a
      *> resultant-identifier without ROUNDED.
      *> A = 1000000000000000.000000000000001, B = 1.5:
      *> exact product 1500000000000000.0000000000000015 (32 digits),
      *> rounded to 31 digits 1500000000000000.000000000000002.
      *> Format 2 (GIVING C) and format 1 (BY D) both store ...002;
      *> a plain truncation would store ...001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 9(16)V9(15) VALUE 1000000000000000.000000000000001.
       01 B  PIC 9V9 VALUE 1.5.
       01 C  PIC 9(16)V9(15).
       01 D  PIC 9(16)V9(15) VALUE 1000000000000000.000000000000001.
       01 E  PIC 9(16).9(15).
       PROCEDURE DIVISION.
           MULTIPLY A BY B GIVING C
           MOVE C TO E
           DISPLAY E
           MULTIPLY B BY D
           MOVE D TO E
           DISPLAY E
           STOP RUN.
