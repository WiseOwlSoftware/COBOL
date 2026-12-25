      *>--- conformance-case
      *> id: 2002-GR-7_2_7_2-1
      *> rules: [2002-GR-7.2.7.2-1, 2014-GR-7.3.7.2-1, GR-7.3.8.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:7.2.7.2 GR1 (Constant conditional expression). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAL AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEPREC.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF VAL = 1 OR VAL = 2 AND VAL = 3
           DISPLAY "AND-BEFORE-OR"
       >>ELSE
           DISPLAY "WRONG-1"
       >>END-IF
       >>IF NOT VAL = 2 AND VAL = 1
           DISPLAY "NOT-BEFORE-AND"
       >>ELSE
           DISPLAY "WRONG-2"
       >>END-IF
       >>IF NOT VAL = 1 AND VAL = 2
           DISPLAY "WRONG-4"
       >>ELSE
           DISPLAY "NOT-OF-ONE-RELATION"
       >>END-IF
       >>IF (VAL = 1 OR VAL = 2) AND VAL = 3
           DISPLAY "WRONG-3"
       >>ELSE
           DISPLAY "PARENS-FIRST"
       >>END-IF
           STOP RUN.
