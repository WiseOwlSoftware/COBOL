      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_19
      *> rules: [2002-GR-14.5.12.1.5-T14.19, 2014-GR-14.6.12.1.5-T14.24]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 19 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FLOWIMP.
000300 PROCEDURE DIVISION.
000400 >>TURN EC-FLOW-IMP CHECKING ON
000500     DISPLAY "OK"
000600     STOP RUN.
