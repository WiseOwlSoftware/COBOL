      *>--- conformance-case
      *> id: boolean_expressions_in_a_constant_condition
      *> rules: [2002-SR-7.2.7.1-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:7.2.7.1 SR3: a boolean expression in a constant
      *> conditional expression is formed as §2002:7.2.6 says, that
      *> is as an ordinary one of boolean literals (§2002:7.2.6.1
      *> SR1).
      *> 1 1100 B-AND 1010 is 1000, true. 2 1100 B-XOR 1010 is not
      *> 1000 but 0110, false. 3 B-NOT 1100 is 0011, true. 4
      *> parentheses: (1100 B-AND 1010) B-OR 0001 is 1001, true. 5
      *> NOT with the relation: 1100 B-OR 0011 is 1111, false. 6 a
      *> boolean condition (SR1b): B-NOT 1 is 0, false. 7 in a
      *> complex condition with a defined condition (SR1d), true.
      *> Each directive compiles one of two DISPLAY statements, so
      *> a wrong evaluation prints WRONG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEBOOL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF B"1100" B-AND B"1010" = B"1000"
           DISPLAY "1 TRUE"
           >>ELSE
           DISPLAY "1 WRONG"
           >>END-IF
           >>IF B"1100" B-XOR B"1010" = B"1000"
           DISPLAY "2 WRONG"
           >>ELSE
           DISPLAY "2 FALSE"
           >>END-IF
           >>IF B-NOT B"1100" = B"0011"
           DISPLAY "3 TRUE"
           >>ELSE
           DISPLAY "3 WRONG"
           >>END-IF
           >>IF (B"1100" B-AND B"1010") B-OR B"0001" = B"1001"
           DISPLAY "4 TRUE"
           >>ELSE
           DISPLAY "4 WRONG"
           >>END-IF
           >>IF B"1100" B-OR B"0011" NOT = B"1111"
           DISPLAY "5 WRONG"
           >>ELSE
           DISPLAY "5 FALSE"
           >>END-IF
           >>IF B-NOT B"1"
           DISPLAY "6 WRONG"
           >>ELSE
           DISPLAY "6 FALSE"
           >>END-IF
           >>IF B"1" B-AND B"1" = B"1" AND NOSUCH IS NOT DEFINED
           DISPLAY "7 TRUE"
           >>ELSE
           DISPLAY "7 WRONG"
           >>END-IF
           STOP RUN.
