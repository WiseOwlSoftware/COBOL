      *>--- conformance-case
      *> id: 2002-FMT-7_2_10_1
      *> rules: [2002-FMT-7.2.10.1, 2014-FMT-7.3.10.1, 2014-SR-7.3.5-p1,
      *>    2002-SR-7.2.5-p1, 2002-GR-7.2.4-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.10.1 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE 1 + 2
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN 2 THRU 4
           DISPLAY "TWO-FOUR"
       >>WHEN 3
           DISPLAY "THREE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN 1 > 2
           DISPLAY "X"
       >>WHEN 2 > 1
           DISPLAY "Y"
       >>WHEN OTHER
           DISPLAY "Z"
       >>END-EVALUATE
           STOP RUN.
