      *>--- conformance-case
      *> id: GR-7_3_11_4-8
      *> rules: [GR-7.3.11.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.11.4 GR8 (DEFINE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.11.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE MY-VAL AS 5
       >>DEFINE MY-STR AS "HELLO"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFLIT.
       PROCEDURE DIVISION.
       >>IF MY-VAL = 5
           DISPLAY "FIVE"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
       >>IF MY-STR = "HELLO"
           DISPLAY "HELLO"
       >>ELSE
           DISPLAY "NOT HELLO"
       >>END-IF
           STOP RUN.
