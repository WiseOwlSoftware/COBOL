      *>--- conformance-case
      *> id: suite14_cce_boolean_condition
      *> rules: [SR-7.3.8.2-3, 2002-SR-7.2.7.1-3, 2014-SR-7.3.7.1-3,
      *>    2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1, SR-7.3.8.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:7.3.7.1 SR3: "A boolean expression in a constant
      *> conditional expression shall be formed in accordance with
      *> 7.3.6, Compile-time boolean expressions."
      *> Each IF directive holds a boolean condition (§2014:7.3.7.1
      *> SR1 b): a boolean expression of boolean literals of length
      *> one, true when its result is 1. Precedence is B-NOT, B-AND,
      *> B-XOR, B-OR (§2014:8.8.2). 1: 1 XOR 1 = 0. 2: 1 AND 1 = 1. 3:
      *> (NOT 0) AND 0 = 0; NOT over the whole would give 1. 4: 1 OR
      *> (1 XOR 1) = 1; left to right would give 0. 5: (1 OR 1) XOR 1
      *> = 0, the parentheses first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CCEBC.
       PROCEDURE DIVISION.
       MAIN-P.
       >>IF B"1" B-XOR B"1"
           DISPLAY "1 TRUE"
       >>ELSE
           DISPLAY "1 FALSE"
       >>END-IF
       >>IF B"1" B-AND B"1"
           DISPLAY "2 TRUE"
       >>ELSE
           DISPLAY "2 FALSE"
       >>END-IF
       >>IF B-NOT B"0" B-AND B"0"
           DISPLAY "3 TRUE"
       >>ELSE
           DISPLAY "3 FALSE"
       >>END-IF
       >>IF B"1" B-OR B"1" B-XOR B"1"
           DISPLAY "4 TRUE"
       >>ELSE
           DISPLAY "4 FALSE"
       >>END-IF
       >>IF (B"1" B-OR B"1") B-XOR B"1"
           DISPLAY "5 TRUE"
       >>ELSE
           DISPLAY "5 FALSE"
       >>END-IF
           STOP RUN.
