      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_4-legal
      *> rules: [2002-SR-13.16.38.5-T12.4]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.5 Table 12 row 4 (PICTURE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 12 (Format 2) row '+' is empty, so no
      *> symbol may precede '+' in a LOCALE picture. The test's PIC +999
      *> is Format 1, which Table 12 does not govern; what the text
      *> leaves to the implementor, which this test does not show: GR11:
      *> 'otherwise, the current locale is used'; GR13: '+' sign
      *> representation 'is determined from the locale'. The locale and
      *> its LC_MONETARY editing are left open, so locale-edited output
      *> is not portable; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC     PIC S9(3) VALUE -45.
       01 WS-ED      PIC +9(5) LOCALE SIZE 12.
       PROCEDURE DIVISION.
           MOVE WS-SRC TO WS-ED
           DISPLAY "LOCALE PICTURE WITH LEADING + ACCEPTED"
           STOP RUN.
