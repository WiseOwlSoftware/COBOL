      *>--- conformance-case
      *> id: 2002-SR-6_2_6-p3
      *> rules: [2002-SR-6.2.6-p3, 2014-SR-6.3.6-p3, 2014-SR-6.3.6.2-p1,
      *>    2002-SR-6.2.6.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:6.2.6 p3 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTTEST.
      * COMMENT LINE: DISPLAY "X".
       PROCEDURE DIVISION.
           DISPLAY "ONE". *> INLINE COMMENT: DISPLAY "TWO".
           DISPLAY "THREE".
           STOP RUN.
