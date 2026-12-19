      *>--- conformance-case
      *> id: SR-7_3_3-10
      *> rules: [SR-7.3.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.3 SR10 (Compiler directives). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL-A AS 3
       >>DEFINE VAL-B AS "XY"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDLIT.
       PROCEDURE DIVISION.
       >>IF VAL-A = 3
           DISPLAY "NUMERIC MATCH"
       >>ELSE
           DISPLAY "NUMERIC OTHER"
       >>END-IF
       >>IF VAL-B = "XY"
           DISPLAY "ALPHA MATCH"
       >>ELSE
           DISPLAY "ALPHA OTHER"
       >>END-IF
           STOP RUN.
