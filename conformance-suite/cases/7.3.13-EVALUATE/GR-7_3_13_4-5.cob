      *>--- conformance-case
      *> id: GR-7_3_13_4-5
      *> rules: [GR-7.3.13.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.4 GR5 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.13.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE MYVAR AS 3
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE MYVAR
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
