      *>--- conformance-case
      *> id: 2002-SR-6_3_3_2-p1
      *> rules: [2002-SR-6.3.3.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.3.3.2 p1 (Comments). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INLCOM. *> inline comment after a header
       PROCEDURE DIVISION.
           DISPLAY "A" *> DISPLAY "B"
           DISPLAY "C"      *> DISPLAY "D"
           STOP RUN.
