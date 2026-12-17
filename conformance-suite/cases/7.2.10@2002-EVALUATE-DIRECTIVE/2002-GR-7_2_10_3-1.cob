      *>--- conformance-case
      *> id: 2002-GR-7_2_10_3-1
      *> rules: [2002-GR-7.2.10.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.10.3 GR1 (EVALUATE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       REPLACE ==MSG-ONE== BY =="ONE"==
               ==MSG-TWO== BY =="TWO"==.
       >>EVALUATE 2
       >>WHEN 1
           DISPLAY MSG-ONE
       >>WHEN 2
           DISPLAY MSG-TWO
       >>END-EVALUATE
           STOP RUN.
