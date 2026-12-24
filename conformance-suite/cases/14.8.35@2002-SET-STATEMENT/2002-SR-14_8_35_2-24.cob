      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-24
      *> rules: [2002-SR-14.8.35.2-24]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR24 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> SR24: if USER-DEFAULT is the first operand, identifier-10 or
      *> locale-name-1 shall be in TO. 'TO MY-LOC' is valid, but DISPLAY
      *> WS-SUM shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUDEF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOC IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC 9(3) VALUE 12.
       01  WS-B        PIC 9(3) VALUE 30.
       01  WS-SUM      PIC 9(3) VALUE 0.
       01  WS-SUM-E    PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE SET"
           SET LOCALE USER-DEFAULT TO MY-LOC
           ADD WS-A TO WS-B GIVING WS-SUM
           MOVE WS-SUM TO WS-SUM-E
           DISPLAY "AFTER SET"
           DISPLAY WS-SUM-E
           STOP RUN.
