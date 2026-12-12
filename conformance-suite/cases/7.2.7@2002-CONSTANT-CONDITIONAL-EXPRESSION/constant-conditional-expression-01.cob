      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2cce01_nonnumeric_relation
      *> rules: [2002-GR-7.2.7.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.2 GR2 - "For a simple relation condition where the
      *>   operands are not numeric or boolean, no collating sequence is
      *>   used for the comparison. A character by character comparison
      *>   for equality based on the binary value of each character's
      *>   encoding is used. If the literals are of unequal length they
      *>   are not equal." NOTE: "uppercase and lowercase letters are
      *>   not equivalent". The operators are the 2002 set, "IS [NOT]
      *>   EQUAL TO" or "IS [NOT] =" (§2002:7.2.7.1 SR1a.2), over
      *>   alphanumeric and national literals and a compilation variable
      *>   that references an alphanumeric literal (§2002:7.2.9.3 GR7).
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   CASE-NE       "abc" = "ABC": lowercase and uppercase differ.
      *>   LEN-NE        "AB" = "AB ": unequal length, not equal (an
      *>                 ordinary relation pads with spaces and would be
      *>                 equal).
      *>   EQ            "AB" IS EQUAL TO "AB".
      *>   NE            "AB" IS NOT = "AC".
      *>   NOT-EQ-FALSE  "AB" IS NOT EQUAL TO "AB" is FALSE.
      *>   NAT-EQ        N"AB" = N"AB".
      *>   NAT-CASE-NE   N"ab" = N"AB".
      *>   NAT-LEN-NE    N"AB" = N"AB ".
      *>   VAR-CASE-NE   V (references "abc") = "ABC".
      *>   VAR-EQ        V = "abc".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       >>IF "abc" = "ABC"
           DISPLAY "CASE-EQ-BAD"
       >>ELSE
           DISPLAY "CASE-NE"
       >>END-IF
       >>IF "AB" = "AB "
           DISPLAY "LEN-EQ-BAD"
       >>ELSE
           DISPLAY "LEN-NE"
       >>END-IF
       >>IF "AB" IS EQUAL TO "AB"
           DISPLAY "EQ"
       >>ELSE
           DISPLAY "EQ-BAD"
       >>END-IF
       >>IF "AB" IS NOT = "AC"
           DISPLAY "NE"
       >>ELSE
           DISPLAY "NE-BAD"
       >>END-IF
       >>IF "AB" IS NOT EQUAL TO "AB"
           DISPLAY "NOT-EQ-BAD"
       >>ELSE
           DISPLAY "NOT-EQ-FALSE"
       >>END-IF
       >>IF N"AB" = N"AB"
           DISPLAY "NAT-EQ"
       >>ELSE
           DISPLAY "NAT-EQ-BAD"
       >>END-IF
       >>IF N"ab" = N"AB"
           DISPLAY "NAT-CASE-BAD"
       >>ELSE
           DISPLAY "NAT-CASE-NE"
       >>END-IF
       >>IF N"AB" = N"AB "
           DISPLAY "NAT-LEN-BAD"
       >>ELSE
           DISPLAY "NAT-LEN-NE"
       >>END-IF
       >>DEFINE V AS "abc"
       >>IF V = "ABC"
           DISPLAY "VAR-CASE-BAD"
       >>ELSE
           DISPLAY "VAR-CASE-NE"
       >>END-IF
       >>IF V = "abc"
           DISPLAY "VAR-EQ"
       >>ELSE
           DISPLAY "VAR-EQ-BAD"
       >>END-IF
           GOBACK.
       END PROGRAM G2CCE01.
      *>--- test
      *> id: g2cce01_permitted_forms
      *> rules: [2002-SR-7.2.7.1-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1 - a constant conditional expression "shall be
      *>   one of the following": a) a relation condition of literals,
      *>   arithmetic or boolean expressions of literals, formed per
      *>   8.8.4.1.1, operands "of the same category", and for
      *>   non-numeric literals only IS [NOT] EQUAL TO / IS [NOT] =;
      *>   b) a boolean condition (8.8.4.1.2) "in which all operands are
      *>   boolean literals"; c) a defined condition; d) a complex
      *>   condition per 8.8.4.2 (AND, OR, NOT) without abbreviation.
      *>   Each form is written below; the refused forms (<>, a
      *>   non-numeric <, mixed category, abbreviation, XOR, a boolean
      *>   condition of length 2) are g2cce02..g2cce08 in this folder.
      *> EXPECTED OUTPUT, DERIVED (§2002:7.2.13.3 GR2 includes text-1
      *>   when TRUE, GR3 text-2 when FALSE):
      *>   R1-TRUE   a)2: "A" = "A" AND "A" IS NOT EQUAL TO "B".
      *>   R2-TRUE   d): NOT, AND, OR precedence (§2002:8.8.4.2.3):
      *>             1 = 1 OR (1 = 2 AND 1 = 2) is TRUE; left to right
      *>             it would be FALSE.
      *>   R3-TRUE   d): NOT 1 = 2.
      *>   R4-TRUE   b): B"1" is 1 (§2002:8.8.4.1.2.3 GR1).
      *>   R5-FALSE  b): B"0" is FALSE, text-2.
      *>   R6-TRUE   d) of b): NOT B"0".
      *>   R7-TRUE   c) in d): X1 IS DEFINED AND X9 IS NOT DEFINED.
      *>   R8-TRUE   a) boolean expressions: B"1100" B-AND B"1010" is
      *>             B"1000", category boolean, = permitted.
      *>   R9-TRUE   a) arithmetic: 2 * 3 + 1 >= 7 (numeric operands
      *>             take any 8.8.4.1.1 operator).
      *>   R10-FALSE a) arithmetic: 2 * 3 + 1 > 7 is FALSE, text-2.
      *>   R11-TRUE  a)2 numeric IS NOT =: 1 IS NOT = 2.
      *>   R12-TRUE  d) parentheses: (1 = 2 OR 1 = 1) AND 2 = 2.
       >>DEFINE X1 AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE09.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF "A" = "A" AND "A" IS NOT EQUAL TO "B"
           DISPLAY "R1-TRUE"
           >>ELSE
           DISPLAY "R1-FALSE"
           >>END-IF
           >>IF 1 = 1 OR 1 = 2 AND 1 = 2
           DISPLAY "R2-TRUE"
           >>ELSE
           DISPLAY "R2-FALSE"
           >>END-IF
           >>IF NOT 1 = 2
           DISPLAY "R3-TRUE"
           >>ELSE
           DISPLAY "R3-FALSE"
           >>END-IF
           >>IF B"1"
           DISPLAY "R4-TRUE"
           >>ELSE
           DISPLAY "R4-FALSE"
           >>END-IF
           >>IF B"0"
           DISPLAY "R5-TRUE"
           >>ELSE
           DISPLAY "R5-FALSE"
           >>END-IF
           >>IF NOT B"0"
           DISPLAY "R6-TRUE"
           >>ELSE
           DISPLAY "R6-FALSE"
           >>END-IF
           >>IF X1 IS DEFINED AND X9 IS NOT DEFINED
           DISPLAY "R7-TRUE"
           >>ELSE
           DISPLAY "R7-FALSE"
           >>END-IF
           >>IF B"1100" B-AND B"1010" = B"1000"
           DISPLAY "R8-TRUE"
           >>ELSE
           DISPLAY "R8-FALSE"
           >>END-IF
           >>IF 2 * 3 + 1 >= 7
           DISPLAY "R9-TRUE"
           >>ELSE
           DISPLAY "R9-FALSE"
           >>END-IF
           >>IF 2 * 3 + 1 > 7
           DISPLAY "R10-TRUE"
           >>ELSE
           DISPLAY "R10-FALSE"
           >>END-IF
           >>IF 1 IS NOT = 2
           DISPLAY "R11-TRUE"
           >>ELSE
           DISPLAY "R11-FALSE"
           >>END-IF
           >>IF (1 = 2 OR 1 = 1) AND 2 = 2
           DISPLAY "R12-TRUE"
           >>ELSE
           DISPLAY "R12-FALSE"
           >>END-IF
           GOBACK.
       END PROGRAM G2CCE09.
      *>--- test
      *> id: g2cce02_alnum_not_equal_sign_refused
      *> rules: [2002-SR-7.2.7.1-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1a - the condition is formed per 8.8.4.1.1,
      *>   whose 2002 operators have no <>, and for non-numeric
      *>   literals the operator "shall be" IS [NOT] EQUAL TO or
      *>   IS [NOT] =. (2023 admits IS <>; 2002 does not.)
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE02.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF "A" <> "B"
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce03_numeric_not_equal_sign_refused
      *> rules: [2002-SR-7.2.7.1-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1a - the condition "shall be formed according
      *>   to the rules in 8.8.4.1.1, Relation conditions", and the
      *>   2002 relational operators of 8.8.4.1.1 have no <>.
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE03.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF 1 <> 2
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce04_alnum_less_than_refused
      *> rules: [2002-SR-7.2.7.1-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1a.2 - "If literals are specified and they are
      *>   not numeric literals, the relational operator shall be"
      *>   IS [NOT] EQUAL TO or IS [NOT] =; < is not.
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE04.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF "A" < "B"
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce05_mixed_category_refused
      *> rules: [2002-SR-7.2.7.1-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1a.1 - "The operands shall be of the same
      *>   category": 1 is numeric, "A" alphanumeric.
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE05.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF 1 = "A"
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce06_abbreviated_refused
      *> rules: [2002-SR-7.2.7.1-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1d - "Abbreviated combined relation conditions
      *>   shall not be specified": 1 = 1 OR 2 abbreviates 1 = 2.
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE06.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF 1 = 1 OR 2
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce07_xor_refused
      *> rules: [2002-SR-7.2.7.1-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1d - a complex condition "as specified in
      *>   8.8.4.2"; the 2002 logical operators are AND, OR and NOT
      *>   (§2002:8.8.4.2), so XOR forms no 2002 complex condition.
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE07.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF 1 = 1 XOR 1 = 2
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce08_boolean_condition_length_refused
      *> rules: [2002-SR-7.2.7.1-1]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR1b - a boolean condition "as specified in
      *>   8.8.4.1.2", whose expression "shall reference only boolean
      *>   items of length 1" (§2002:8.8.4.1.2.2 SR1); B"11" has two.
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE08.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF B"11"
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce11_exponentiation_refused
      *> rules: [2002-SR-7.2.7.1-2]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR2 - the arithmetic expression is "formed in
      *>   accordance with 7.2.5", and §2002:7.2.5.1 SR1a: "The
      *>   exponentiation operator shall not be specified".
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE11.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF 2 ** 3 = 8
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce12_division_by_zero_refused
      *> rules: [2002-SR-7.2.7.1-2]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR2 with §2002:7.2.5.1 SR1c - "a division by
      *>   zero does not occur".
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF 4 / (2 - 2) = 0
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
      *>--- test
      *> id: g2cce13_floating_literal_refused
      *> rules: [2002-SR-7.2.7.1-2]
      *> portable: unverified
      *>---
      *> §2002:7.2.7.1 SR2 with §2002:7.2.5.1 SR1b - "All operands
      *>   shall be fixed-point numeric literals"; 1.0E1 is a
      *>   floating-point numeric literal.
      *>   The >>IF line violates the rule; the program is refused at
      *>   --std 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE13.
       PROCEDURE DIVISION.
       MAIN-PARA.
           >>IF 1.0E1 + 0 = 10
           DISPLAY "TAKEN"
           >>END-IF
           DISPLAY "END"
           STOP RUN.
