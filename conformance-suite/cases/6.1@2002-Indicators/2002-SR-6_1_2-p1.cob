      *>--- conformance-case
      *> id: 2002-SR-6_1_2-p1
      *> rules: [2002-SR-6.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.1.2 p1 (Indicators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOATIND.
       PROCEDURE DIVISION.
           *> THIS WHOLE LINE IS A FLOATING COMMENT
           DISPLAY "OK" *> INLINE FLOATING COMMENT
           DISPLAY "DONE"
           STOP RUN.
