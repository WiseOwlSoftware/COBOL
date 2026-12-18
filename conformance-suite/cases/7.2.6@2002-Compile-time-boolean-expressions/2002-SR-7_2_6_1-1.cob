      *>--- conformance-case
      *> id: 2002-SR-7_2_6_1-1
      *> rules: [2002-SR-7.2.6.1-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.6.1 SR1 (Compile-time boolean expressions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * CTBOOL: compile-time boolean expressions in >>IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTBOOL.
       PROCEDURE DIVISION.
       >>IF B"1" B-AND B"0" = B"0"
           DISPLAY "AND-ZERO"
       >>ELSE
           DISPLAY "AND-ONE"
       >>END-IF
       >>IF B"10" B-OR B"01" = B"11"
           DISPLAY "OR-ELEVEN"
       >>ELSE
           DISPLAY "OR-OTHER"
       >>END-IF
           STOP RUN.
