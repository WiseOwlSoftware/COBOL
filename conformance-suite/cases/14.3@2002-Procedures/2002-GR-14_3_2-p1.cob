      *>--- conformance-case
      *> id: 2002-GR-14_3_2-p1
      *> rules: [2002-GR-14.3.2-p1, 2014-SR-14.4-p1, 2014-GR-14.4.2-p1,
      *>    2002-SR-14.3-p1, SR-14.4.1-p1, GR-14.4.3-p1, FMT-14.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.3.2 p1 (Procedures). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARA1.
       PROCEDURE DIVISION.
           DISPLAY "START".
           PERFORM P1.
           DISPLAY "MID".
           PERFORM P1 THRU P2.
           STOP RUN.
       P1.
       P2.
           DISPLAY "P2".
