      *>--- conformance-case
      *> id: GR-7_3_11_4-5
      *> rules: [GR-7.3.11.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.11.4 GR5 (DEFINE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:7.3.11.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL AS 2.5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFLIT.
       PROCEDURE DIVISION.
       >>IF VAL > 2
           DISPLAY "VAL IS 2.5"
       >>ELSE
           DISPLAY "VAL TRUNCATED"
       >>END-IF
       >>IF VAL < 3
           DISPLAY "VAL LT 3"
       >>ELSE
           DISPLAY "VAL NOT LT 3"
       >>END-IF
           STOP RUN.
