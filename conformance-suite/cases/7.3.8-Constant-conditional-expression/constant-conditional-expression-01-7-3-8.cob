      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c05-cce-arith-division-by-zero
      *> rules: [SR-7.3.8.2-2]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.8.2 SR2 via §2023:7.3.6.2 SR1c — see the >>IF below
      *> Rule: "An arithmetic expression in a constant conditional
      *>   expression shall be formed in accordance with 7.3.6,
      *>   Compile-time arithmetic expressions."
      *> cite.py --check 7.3.8.2 "An arithmetic expression in a constant
      *>   conditional expression shall be formed in accordance with
      *>   7.3.6" -> OK  §2023:7.3.8.2 SR2  (Syntax rules)
      *> cite.py --check 7.3.6.2 "The expression shall be specified in
      *>   such a way that a division by zero cannot occur" -> OK
      *>   §2023:7.3.6.2 SR1c  (Syntax rules)
      *> The >>IF below is otherwise a well-formed relation cce; only
      *>   its arithmetic operand breaks §2023:7.3.6, so the only reason to
      *>   reject is SR2 (COBOL1619, the directive-expression
      *>   formation diagnostic).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05F.
       PROCEDURE DIVISION.
       MAIN.
       >>IF 1 / 0 = 1
           DISPLAY "SELECTED".
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: l1c05-cce-arith-exponentiation
      *> rules: [SR-7.3.8.2-2]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.8.2 SR2 via §2023:7.3.6.2 SR1a — see the >>IF below
      *> Rule: "An arithmetic expression in a constant conditional
      *>   expression shall be formed in accordance with 7.3.6,
      *>   Compile-time arithmetic expressions."
      *> cite.py --check 7.3.8.2 "An arithmetic expression in a constant
      *>   conditional expression shall be formed in accordance with
      *>   7.3.6" -> OK  §2023:7.3.8.2 SR2  (Syntax rules)
      *> cite.py --check 7.3.6.2 "The exponentiation operator shall not
      *>   be specified" -> OK  §2023:7.3.6.2 SR1a  (Syntax rules)
      *> The >>IF below is otherwise a well-formed relation cce; only
      *>   its arithmetic operand breaks §2023:7.3.6, so the only reason to
      *>   reject is SR2 (COBOL1619, the directive-expression
      *>   formation diagnostic).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05E.
       PROCEDURE DIVISION.
       MAIN.
       >>IF 2 ** 2 = 4
           DISPLAY "SELECTED".
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: l1c05-cce-arith-nonnumeric-operand
      *> rules: [SR-7.3.8.2-2]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.8.2 SR2 via §2023:7.3.6.2 SR1b — see the >>IF below
      *> Rule: "An arithmetic expression in a constant conditional
      *>   expression shall be formed in accordance with 7.3.6,
      *>   Compile-time arithmetic expressions."
      *> cite.py --check 7.3.8.2 "An arithmetic expression in a constant
      *>   conditional expression shall be formed in accordance with
      *>   7.3.6" -> OK  §2023:7.3.8.2 SR2  (Syntax rules)
      *> cite.py --check 7.3.6.2 "All operands shall be fixed-point
      *>   numeric literals or arithmetic expressions in which all
      *>   operands are fixed-point numeric literals" -> OK  §2023:7.3.6.2 SR1
      *>   b)  (Syntax rules)
      *> The >>IF below is otherwise a well-formed relation cce; only
      *>   its arithmetic operand breaks §2023:7.3.6, so the only reason to
      *>   reject is SR2 (COBOL1619, the directive-expression
      *>   formation diagnostic).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05G.
       PROCEDURE DIVISION.
       MAIN.
       >>IF "1" + 1 = 2
           DISPLAY "SELECTED".
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: l1c05_cce_arith_expression
      *> rules: [SR-7.3.8.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.8.2 SR2 — an arithmetic expression in a >>IF cce is a
      *>   §2023:7.3.6 expression
      *> Rule: "An arithmetic expression in a constant conditional
      *>   expression shall be formed in accordance with 7.3.6,
      *>   Compile-time arithmetic expressions."
      *> cite.py --check 7.3.8.2 "An arithmetic expression in a constant
      *>   conditional expression shall be formed in accordance with
      *>   7.3.6" -> OK  §2023:7.3.8.2 SR2  (Syntax rules)
      *> cite.py --check 7.3.6.3 "The final result of the arithmetic
      *>   expression shall be truncated to the integer part of the
      *>   value" -> OK  §2023:7.3.6.3 GR3  (General rules)
      *> The admitting half of SR2: a well-formed §2023:7.3.6 expression is
      *>   accepted in a cce and evaluated by §2023:7.3.6 (§2023:8.8.1 precedence,
      *>   GR3 final truncation). The rejecting halves (§2023:7.3.6.2 SR1 a,
      *>   b, c) are the negatives l1c05-cce-arith-*.
      *> Derivation:
      *>   7 / 2 = 3.5, truncated to 3; 3 = 3 TRUE     -> "A1-TRUE"
      *>   1.5 + 0 = 1.5, truncated to 1; 1 = 1 TRUE   -> "A2-TRUE"
      *>   1 + 2 * 3: * binds first (§2023:8.8.1) = 7; TRUE -> "A3-TRUE"
      *>   -7 / 2 = -3.5, integer part -3 (toward zero); -3 < -3 is
      *>     FALSE (INTEGER would give -4 < -3, TRUE) -> "A4-FALSE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05D.
       PROCEDURE DIVISION.
       MAIN.
       >>IF 7 / 2 = 3
           DISPLAY "A1-TRUE".
       >>ELSE
           DISPLAY "A1-FALSE".
       >>END-IF
       >>IF 1.5 + 0 = 1
           DISPLAY "A2-TRUE".
       >>ELSE
           DISPLAY "A2-FALSE".
       >>END-IF
       >>IF 1 + 2 * 3 = 7
           DISPLAY "A3-TRUE".
       >>ELSE
           DISPLAY "A3-FALSE".
       >>END-IF
       >>IF -7 / 2 < -3
           DISPLAY "A4-TRUE".
       >>ELSE
           DISPLAY "A4-FALSE".
       >>END-IF
           GOBACK.
       END PROGRAM L1C05D.
      *>--- test
      *> id: l1c05-cce-boolean-alnum-operand
      *> rules: [SR-7.3.8.2-3]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.8.2 SR3 via §2023:7.3.7.2 SR1 — an alphanumeric operand of
      *>   B-AND
      *> Rule: "A boolean expression in a constant conditional
      *>   expression shall be formed in accordance with 7.3.7,
      *>   Compile-time boolean expressions."
      *> cite.py --check 7.3.8.2 "A boolean expression in a constant
      *>   conditional expression shall be formed in accordance with
      *>   7.3.7" -> OK  §2023:7.3.8.2 SR3  (Syntax rules)
      *> cite.py --check 7.3.7.2 "all operands shall be boolean literals
      *>   or boolean expressions in which all operands are boolean
      *>   literals" -> OK  §2023:7.3.7.2 SR1  (Syntax rule)
      *> The >>IF below is otherwise a well-formed relation cce; only
      *>   the non-boolean operand of B-AND breaks §2023:7.3.7, so the only
      *>   reason to reject is SR3 (COBOL1619).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05I.
       PROCEDURE DIVISION.
       MAIN.
       >>IF B"1" B-AND "1" = B"1"
           DISPLAY "SELECTED".
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: l1c05-cce-boolean-numeric-operand
      *> rules: [SR-7.3.8.2-3]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.8.2 SR3 via §2023:7.3.7.2 SR1 — a numeric operand of B-AND
      *> Rule: "A boolean expression in a constant conditional
      *>   expression shall be formed in accordance with 7.3.7,
      *>   Compile-time boolean expressions."
      *> cite.py --check 7.3.8.2 "A boolean expression in a constant
      *>   conditional expression shall be formed in accordance with
      *>   7.3.7" -> OK  §2023:7.3.8.2 SR3  (Syntax rules)
      *> cite.py --check 7.3.7.2 "all operands shall be boolean literals
      *>   or boolean expressions in which all operands are boolean
      *>   literals" -> OK  §2023:7.3.7.2 SR1  (Syntax rule)
      *> The >>IF below is otherwise a well-formed relation cce; only
      *>   the non-boolean operand of B-AND breaks §2023:7.3.7, so the only
      *>   reason to reject is SR3 (COBOL1619).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05J.
       PROCEDURE DIVISION.
       MAIN.
       >>IF B"1" B-AND 1 = B"1"
           DISPLAY "SELECTED".
       >>END-IF
           STOP RUN.
      *>--- test
      *> id: l1c05_cce_boolean_expression
      *> rules: [SR-7.3.8.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.8.2 SR3 — a boolean expression in a >>IF cce is a
      *>   §2023:7.3.7 expression
      *> Rule: "A boolean expression in a constant conditional
      *>   expression shall be formed in accordance with 7.3.7,
      *>   Compile-time boolean expressions."
      *> cite.py --check 7.3.8.2 "A boolean expression in a constant
      *>   conditional expression shall be formed in accordance with
      *>   7.3.7" -> OK  §2023:7.3.8.2 SR3  (Syntax rules)
      *> cite.py --check 7.3.7.2 "all operands shall be boolean literals
      *>   or boolean expressions in which all operands are boolean
      *>   literals" -> OK  §2023:7.3.7.2 SR1  (Syntax rule)
      *> cite.py --check 7.3.7.3 "The order of precedence and the rules
      *>   for evaluation of compile-time boolean expressions are shown
      *>   in 8.8.2" -> OK  §2023:7.3.7.3 GR1  (General rule)
      *> cite.py --check 8.8.2 "1st — negation (B-NOT)" -> OK  §2023:8.8.2 GR7
      *>   b)  (Boolean expressions)
      *> cite.py --check 8.8.2 "3rd — exclusive disjunction (B-XOR)" ->
      *>   OK  §2023:8.8.2 GR7b  (Boolean expressions)
      *> The admitting half of SR3: a boolean expression of boolean
      *>   literals only is accepted in a cce and evaluated per §2023:8.8.2
      *>   (precedence B-NOT, B-AND, B-XOR, B-OR). The rejecting half is
      *>   the negatives l1c05-cce-boolean-*.
      *> Derivation:
      *>   B"1" B-XOR B"1" = B"0": 1 xor 1 = 0; TRUE   -> "B1-TRUE"
      *>   B"1" = B"1" B-AND B"0": right side 0; FALSE -> "B2-FALSE"
      *>   B"1100" B-OR B"0011" = B"1111": TRUE       -> "B3-TRUE"
      *>   B-NOT B"0" B-AND B"0" = B"0": B-NOT first, 1 and 0 = 0, TRUE;
      *>     B-NOT over the whole would give 1, FALSE -> "B4-TRUE"
      *>   B"1" B-OR B"1" B-XOR B"1" = B"1": B-XOR first, 1 xor 1 = 0, 1
      *>     or 0 = 1, TRUE; left to right would give 0, FALSE ->
      *>     "B5-TRUE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05H.
       PROCEDURE DIVISION.
       MAIN.
       >>IF B"1" B-XOR B"1" = B"0"
           DISPLAY "B1-TRUE".
       >>ELSE
           DISPLAY "B1-FALSE".
       >>END-IF
       >>IF B"1" = B"1" B-AND B"0"
           DISPLAY "B2-TRUE".
       >>ELSE
           DISPLAY "B2-FALSE".
       >>END-IF
       >>IF B"1100" B-OR B"0011" = B"1111"
           DISPLAY "B3-TRUE".
       >>ELSE
           DISPLAY "B3-FALSE".
       >>END-IF
       >>IF B-NOT B"0" B-AND B"0" = B"0"
           DISPLAY "B4-TRUE".
       >>ELSE
           DISPLAY "B4-FALSE".
       >>END-IF
       >>IF B"1" B-OR B"1" B-XOR B"1" = B"1"
           DISPLAY "B5-TRUE".
       >>ELSE
           DISPLAY "B5-FALSE".
       >>END-IF
           GOBACK.
       END PROGRAM L1C05H.
