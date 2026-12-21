      *>--- conformance-case
      *> id: GR-7_3_13_4-1
      *> rules: [GR-7.3.13.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.13.4 GR1 (EVALUATE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAR AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       PROCEDURE DIVISION.
       REPLACE ==MSG-A== BY =="REPLACED-TWO"==.
       MAIN-PARA.
       >>EVALUATE VAR
       >>WHEN 1
           DISPLAY "ONE"
       >>WHEN 2
           DISPLAY MSG-A
       >>WHEN OTHER
           DISPLAY "OTHER"
       >>END-EVALUATE
           DISPLAY "DONE"
           STOP RUN.
