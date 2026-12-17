      *>--- conformance-case
      *> id: 2002-SR-6_2_6_1-p1
      *> rules: [2002-SR-6.2.6.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.6.1 p1 (Comments). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * FIXED COMMENT LINE AS FIRST LINE OF THE COMPILATION GROUP
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMTTEST.
           *> FLOATING COMMENT LINE    DISPLAY "NO".
       PROCEDURE DIVISION.
           DISPLAY "A".
      *    DISPLAY "X".
               *> DISPLAY "Y".
           DISPLAY "B".
           STOP RUN.
      * FIXED COMMENT LINE AS LAST LINE
