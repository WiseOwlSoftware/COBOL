      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_2
      *> rules: [2002-SR-13.16.38.5-T12.2]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.5 Table 12 row 2 (PICTURE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 12 governs only Format 2 (PICTURE ...
      *> LOCALE SIZE); its cs row lets only '+' precede the currency
      *> symbol. The test uses Format 1 pictures, judged by Table
      *> 11/Table 9; what the text leaves to the implementor, which this
      *> test does not show: GR11 'otherwise, the current locale is
      *> used'; GR9/GR13 currency string, position and sign 'determined
      *> from that locale category'. Locale content is left to the
      *> implementation/environment, so edited output isn't portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC +$999.99 LOCALE SIZE 12.
       PROCEDURE DIVISION.
           MOVE 12.5 TO E1
           DISPLAY "ACCEPTED"
           STOP RUN.
