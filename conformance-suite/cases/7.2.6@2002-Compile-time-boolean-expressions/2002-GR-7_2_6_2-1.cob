      *>--- conformance-case
      *> id: 2002-GR-7_2_6_2-1
      *> rules: [2002-GR-7.2.6.2-1, 2014-GR-7.3.6.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.6.2 GR1 (Compile-time boolean expressions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.8.2: the precedence is B-NOT, B-AND, B-XOR, B-OR. From
      *> left to right the third expression would be B"0" (1 or 1 is 1,
      *> 1 exclusive or 1 is 0) and the fourth B"0" (1 exclusive or 1 is
      *> 0, 0 and 0 is 0).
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
       >>IF B"1" B-OR B"1" B-XOR B"1" = B"1"
           DISPLAY "XOR-BEFORE-OR"
       >>ELSE
           DISPLAY "OR-OVER-XOR"
       >>END-IF
       >>IF B"1" B-XOR B"1" B-AND B"0" = B"1"
           DISPLAY "AND-BEFORE-XOR"
       >>ELSE
           DISPLAY "XOR-OVER-AND"
       >>END-IF
           STOP RUN.
