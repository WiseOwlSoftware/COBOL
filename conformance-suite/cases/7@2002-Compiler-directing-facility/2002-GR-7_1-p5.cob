      *>--- conformance-case
      *> id: 2002-GR-7_1-p5
      *> rules: [2002-GR-7.1-p5, 2014-GR-7.2-p6, 2014-GR-7.2-p8,
      *>    2014-GR-7.1-p4, 2014-GR-7.2-p5, 2002-GR-7-p4]
      *> accept: [2002, 2014]
      *> files: [MSG.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1 p5 (Compiler directing facility). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TXTORD.
       PROCEDURE DIVISION.
       REPLACE ==ZZZ== BY =='HELLO'==.
           COPY MSG.
           STOP RUN.
