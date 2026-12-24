      *>--- conformance-case
      *> id: 2002-GR-13_16_27_3-3
      *> rules: [GR-13.18.29.4-3, 2002-GR-13.16.27.3-3,
      *>    2014-GR-13.18.29.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.3 GR3 (GROUP-USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.29.4 GR3 keeps the rule: GRP is an alphanumeric
      *> group, so "12" is left justified in it. Fails if the group
      *> takes the class of its numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUSAGE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 G-NUM PIC 9(4).
       PROCEDURE DIVISION.
           MOVE "12" TO GRP
           DISPLAY "[" GRP "]"
           STOP RUN.
