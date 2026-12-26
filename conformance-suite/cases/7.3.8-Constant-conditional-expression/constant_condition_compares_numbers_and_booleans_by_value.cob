      *>--- conformance-case
      *> id: constant_condition_compares_numbers_and_booleans_by_value
      *> rules: [GR-7.3.8.3-2, 2014-GR-7.3.7.2-2, 2002-GR-7.2.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.3 GR2 (§2014:7.3.7.2, §2002:7.2.7.2): "For a simple
      *> relation condition where the operands are not numeric or
      *> boolean, no collating sequence is used for the comparison. A
      *> character by character comparison for equality" is made, and
      *> "If the literals are of unequal length they are not equal." The
      *> operands here are numeric or boolean, so the rule does not hold
      *> for them: numbers are compared by their values, and of two
      *> boolean operands the shorter is extended on the right by
      *> boolean zeros (§2023:8.8.4.2.8).
      *> Fails if the characters of every two literals are compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEVALUE.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF 007 = 7
           DISPLAY "INTEGERS EQUAL"
       >>ELSE
           DISPLAY "INTEGERS DIFFERENT"
       >>END-IF
       >>IF 05 = 5.0
           DISPLAY "DECIMALS EQUAL"
       >>ELSE
           DISPLAY "DECIMALS DIFFERENT"
       >>END-IF
       >>IF B"1" = B"10"
           DISPLAY "BOOLEANS EQUAL"
       >>ELSE
           DISPLAY "BOOLEANS DIFFERENT"
       >>END-IF
           STOP RUN.
