      *>--- conformance-case
      *> id: SR-7_3_13_3-11
      *> rules: [SR-7.3.13.3-11, 2014-FMT-7.3.10.1, 2014-SR-7.3.10.2-11]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR11 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.13.3 SR11) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE CVAL AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE CVAL + 1
       >>WHEN 2
           DISPLAY "WRONG-2"
       >>WHEN 1 + 2
           DISPLAY "THREE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE CVAL
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "NOT-TWO"
       >>END-EVALUATE
           STOP RUN.
