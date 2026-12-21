      *>--- conformance-case
      *> id: SR-7_3_13_3-1
      *> rules: [SR-7.3.13.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.3 SR1 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.13.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE CV-VAL AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
       >>EVALUATE CV-VAL
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN 2 THRU 3
           DISPLAY "TWO-THREE"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN CV-VAL > 1
           DISPLAY "GT1"
       >>WHEN OTHER
           DISPLAY "LE1"
       >>END-EVALUATE
           STOP RUN.
