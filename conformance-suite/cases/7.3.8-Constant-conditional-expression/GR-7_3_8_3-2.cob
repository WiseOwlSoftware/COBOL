      *>--- conformance-case
      *> id: GR-7_3_8_3-2
      *> rules: [GR-7.3.8.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.8.3 GR2 (Constant conditional expression). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCE.
       >>DEFINE CV AS "abc"
       PROCEDURE DIVISION.
       >>IF CV = "ABC"
           DISPLAY "CASE EQUAL"
       >>ELSE
           DISPLAY "CASE DIFFERENT"
       >>END-IF
       >>IF CV = "abc "
           DISPLAY "PAD EQUAL"
       >>ELSE
           DISPLAY "PAD DIFFERENT"
       >>END-IF
       >>IF CV = "abc"
           DISPLAY "SAME"
       >>ELSE
           DISPLAY "NOT SAME"
       >>END-IF
           STOP RUN.
