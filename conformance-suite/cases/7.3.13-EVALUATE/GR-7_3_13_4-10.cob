      *>--- conformance-case
      *> id: GR-7_3_13_4-10
      *> rules: [GR-7.3.13.4-10, 2014-FMT-7.3.10.1, 2014-GR-7.3.10.3-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.4 GR10 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.13.4 GR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
           DISPLAY "START"
       >>EVALUATE VAL
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN 3
           DISPLAY "THREE"
       >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
