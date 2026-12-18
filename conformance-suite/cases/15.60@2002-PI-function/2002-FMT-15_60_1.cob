      *>--- conformance-case
      *> id: 2002-FMT-15_60_1
      *> rules: [2002-FMT-15.60.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.60.1 (PI function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P PIC 9.
       PROCEDURE DIVISION.
           COMPUTE WS-P = FUNCTION PI
           DISPLAY WS-P
           IF FUNCTION PI > 3
              DISPLAY "PI NO ARGS OK"
           ELSE
              DISPLAY "PI BAD"
           END-IF
           STOP RUN.
