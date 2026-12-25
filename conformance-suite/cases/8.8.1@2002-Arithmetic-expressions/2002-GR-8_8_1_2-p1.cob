      *>--- conformance-case
      *> id: 2002-GR-8_8_1_2-p1
      *> rules: [2002-GR-8.8.1.2-p1, 2014-GR-8.8.1.2-p1]
      *> accept: [2002, 2014]
      *> requires: [A.3-16, arithmetic-standard-2002]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> NOT PORTABLE: the result under native arithmetic is the
      *> implementor's (§2002:8.8.1.2); BL=0.99 is that of WiseOwl COBOL
      *> (DOC-A.1-123).
      *> §2002:8.8.1.2 p1 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Its
      *> expected outcome rests on the implementor's determination
      *> DOC-A.1-123 (a nested native quotient carries its operands'
      *> precision plus 14 guard digits, truncated), not on the rule
      *> alone. Placed from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODESTANDARD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ONE  PIC 9 VALUE 1.
       01 BL   USAGE BINARY-LONG VALUE 1.
       01 W    PIC 9V99.
       01 R    PIC 9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W = ONE / 3 * 3
           MOVE W TO R
           DISPLAY "DEC=" R
           COMPUTE W = BL / 3 * 3
           MOVE W TO R
           DISPLAY "BL=" R
           STOP RUN.
