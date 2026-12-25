      *>--- conformance-case
      *> id: GR-7_3_11_4-6
      *> rules: [GR-7.3.11.4-6, 2014-GR-7.3.9.3-1, 2014-GR-7.3.9.3-6,
      *>    GR-7.3.11.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.11.4 GR6 (DEFINE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFARITH.
       >>DEFINE VAL AS 2 + 3 * 4
       >>DEFINE VAL2 AS (VAL - 4) / 5
       PROCEDURE DIVISION.
       >>IF VAL = 14
           DISPLAY "VAL IS 14"
       >>ELSE
           DISPLAY "VAL IS NOT 14"
       >>END-IF
       >>IF VAL2 = 2
           DISPLAY "VAL2 IS 2"
       >>ELSE
           DISPLAY "VAL2 IS NOT 2"
       >>END-IF
           STOP RUN.
