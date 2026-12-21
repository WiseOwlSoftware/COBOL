      *>--- conformance-case
      *> id: GR-7_3_11_4-3
      *> rules: [GR-7.3.11.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.11.4 GR3 (DEFINE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL AS 1
       >>DEFINE VAL AS 2 OVERRIDE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFOVR.
       PROCEDURE DIVISION.
       >>IF VAL = 2
           DISPLAY "VAL IS 2"
       >>ELSE
           DISPLAY "VAL IS NOT 2"
       >>END-IF
       >>IF VAL = 1
           DISPLAY "OLD VALUE KEPT"
       >>ELSE
           DISPLAY "OLD VALUE REPLACED"
       >>END-IF
           STOP RUN.
