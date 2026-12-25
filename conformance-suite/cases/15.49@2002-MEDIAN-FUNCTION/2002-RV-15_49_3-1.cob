      *>--- conformance-case
      *> id: 2002-RV-15_49_3-1
      *> rules: [2002-RV-15.49.3-1, 2014-RV-15.57.3-1,
      *>    2014-RV-15.6-T22.51, 2002-RV-15.5-T22.44]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.49.3 RV1 (MEDIAN function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MEDODD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(3).
       01 WS-S PIC 9(3).
       01  WS-R-E PIC ZZ9.
       01  WS-S-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION MEDIAN(30 1 2)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           COMPUTE WS-S = FUNCTION MEDIAN(9 1 8 2 7)
           MOVE WS-S TO WS-S-E
           DISPLAY WS-S-E
           STOP RUN.
