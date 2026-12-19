      *>--- conformance-case
      *> id: SR-7_3_8_2-3
      *> rules: [SR-7.3.8.2-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.8.2 SR3 (Constant conditional expression). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEBOOL.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF B"1" B-AND B"0" = B"0"
           DISPLAY "AND-OK"
       >>ELSE
           DISPLAY "AND-BAD"
       >>END-IF
       >>IF B"1" B-OR B"0" = B"1"
           DISPLAY "OR-OK"
       >>ELSE
           DISPLAY "OR-BAD"
       >>END-IF
       >>IF B-NOT B"0" = B"1"
           DISPLAY "NOT-OK"
       >>ELSE
           DISPLAY "NOT-BAD"
       >>END-IF
       >>IF B"10" B-XOR B"11" = B"01"
           DISPLAY "XOR-OK"
       >>ELSE
           DISPLAY "XOR-BAD"
       >>END-IF
           STOP RUN.
