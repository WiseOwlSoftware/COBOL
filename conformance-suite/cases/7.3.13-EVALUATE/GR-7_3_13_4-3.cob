      *>--- conformance-case
      *> id: GR-7_3_13_4-3
      *> rules: [GR-7.3.13.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.4 GR3 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:7.3.13.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIRB.
       PROCEDURE DIVISION.
       >>EVALUATE B"1100" B-AND B"1010"
       >>WHEN B"1000"
           DISPLAY "AND 1000"
       >>WHEN OTHER
           DISPLAY "AND OTHER"
       >>END-EVALUATE
       >>EVALUATE B"10"
       >>WHEN B-NOT B"01"
           DISPLAY "NOT 10"
       >>WHEN OTHER
           DISPLAY "NOT OTHER"
       >>END-EVALUATE
           STOP RUN.
