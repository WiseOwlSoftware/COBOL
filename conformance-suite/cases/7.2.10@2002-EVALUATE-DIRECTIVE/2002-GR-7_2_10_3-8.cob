      *>--- conformance-case
      *> id: 2002-GR-7_2_10_3-8
      *> rules: [2002-GR-7.2.10.3-8, 2014-GR-7.3.10.3-8, GR-7.3.13.4-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:7.2.10.3 GR8 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Each text has two lines: "all lines of text-1" of the true
      *> phrase are included and all lines of the others omitted.
      *> Fails if only the line after a WHEN phrase is taken or left.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       >>DEFINE VAL AS 2
       PROCEDURE DIVISION.
       >>EVALUATE TRUE
       >>WHEN VAL = 1
           DISPLAY "ONE"
           DISPLAY "ONE-B"
       >>WHEN VAL = 2
           DISPLAY "TWO"
           DISPLAY "TWO-B"
       >>WHEN OTHER
           DISPLAY "OTHER"
           DISPLAY "OTHER-B"
       >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
