      *>--- conformance-case
      *> id: 2002-GR-7_2_6_2-1
      *> rules: [2002-GR-7.2.6.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.6.2 GR1 (Compile-time boolean expressions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTBOOL.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF B"1" B-OR B"1" B-AND B"0" = B"1"
           DISPLAY "AND-BEFORE-OR"
       >>ELSE
           DISPLAY "LEFT-TO-RIGHT"
       >>END-IF
       >>IF B-NOT B"0" B-AND B"0" = B"0"
           DISPLAY "NOT-BEFORE-AND"
       >>ELSE
           DISPLAY "NOT-OVER-AND"
       >>END-IF
           STOP RUN.
