      *>--- conformance-case
      *> id: 2014-GR-7_3_7_2-1
      *> rules: [2014-GR-7.3.7.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.7.2 GR1 (Constant conditional expression). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NT.
       PROCEDURE DIVISION.
       >>IF NOT VAL = 1 AND VAL = 2
           DISPLAY "N1-T"
       >>ELSE
           DISPLAY "N1-F"
       >>END-IF
       >>IF NOT VAL = 2 OR VAL = 1
           DISPLAY "N2-T"
       >>ELSE
           DISPLAY "N2-F"
       >>END-IF
       >>IF NOT (VAL = 1 AND VAL = 2)
           DISPLAY "N3-T"
       >>ELSE
           DISPLAY "N3-F"
       >>END-IF
           STOP RUN.
