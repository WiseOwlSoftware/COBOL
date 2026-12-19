      *>--- conformance-case
      *> id: 2002-GR-15_5-p1
      *> rules: [2002-GR-15.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION LENGTH("abcd").
           MOVE N TO N-E
           DISPLAY N-E.
           STOP RUN.
