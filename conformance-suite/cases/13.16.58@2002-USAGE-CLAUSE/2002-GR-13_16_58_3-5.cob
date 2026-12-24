      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-5
      *> rules: [GR-13.18.60.4-5, 2002-GR-13.16.58.3-5,
      *>    2014-GR-13.18.60.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR5 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.60.4 GR5 keeps the rule. Fails if a boolean
      *> position takes an alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC 1(16) USAGE BIT VALUE B"1010101010101010".
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH(FLAGS) < 16
               DISPLAY "BITS"
           ELSE
               DISPLAY "NOT BITS"
           END-IF
           STOP RUN.
