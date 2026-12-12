*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: g2ev20n1_arith_exponent_refused
*> rules: [2002-SR-7.2.10.2-14]
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR14 - arithmetic-expression-3 "shall be formed in accordance with 7.2.5, Compile-time arithmetic
*>   expressions"; §2002:7.2.5.1 SR1a "The exponentiation operator shall not be specified." The THRU operand uses **.
IDENTIFICATION DIVISION.
PROGRAM-ID. G2EVDN1.
PROCEDURE DIVISION.
>>EVALUATE 4
>>WHEN 1 THRU 2 ** 3
    DISPLAY "T"
>>END-EVALUATE
    STOP RUN.
*>--- test
*> id: g2ev20n2_arith_divide_zero_refused
*> rules: [2002-SR-7.2.10.2-14]
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR14 - arithmetic-expression-1 "shall be formed in accordance with 7.2.5, Compile-time arithmetic
*>   expressions"; §2002:7.2.5.1 SR1c: "The expression shall be specified in such a way that a division by zero does
*>   not occur". The subject divides by zero.
IDENTIFICATION DIVISION.
PROGRAM-ID. G2EVDN2.
PROCEDURE DIVISION.
>>EVALUATE 10 / 0
>>WHEN 1
    DISPLAY "T"
>>END-EVALUATE
    STOP RUN.
*>--- test
*> id: g2ev20_arith_operand_formation
*> rules: [2002-SR-7.2.10.2-14, 2002-GR-7.2.10.3-6, 2002-GR-7.2.10.3-4, 2002-GR-7.2.10.3-5]
*> accept: [2002]
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR14 - "Arithmetic-expression-1, arithmetic-expression-2, and arithmetic-expression-3 shall be
*>   formed in accordance with 7.2.5, Compile-time arithmetic expressions." 2002 7.2.5 admits any fixed-point numeric
*>   literal (§2002:7.2.5.1 SR1b "All operands shall be fixed-point numeric literals"), so a 31-digit literal is a legal
*>   operand, and evaluates with "Standard arithmetic shall be used for all arithmetic operations" (§2002:7.2.5.2 GR1):
*>   "the exact sum truncated to 32 significant digits" (§2002:8.8.1.3.2), "the exact product truncated to 32
*>   significant digits" (§2002:8.8.1.3.4), "the exact quotient truncated to 32 significant digits" (§2002:8.8.1.3.5),
*>   and the final result "shall be truncated to the integer part of the value" (§2002:7.2.5.2 GR2).
*>   The negatives beside this case refuse the forms 7.2.5 excludes: g2ev20n1 (exponentiation in arithmetic-expression-3,
*>   §2002:7.2.5.1 SR1a "The exponentiation operator shall not be specified") and g2ev20n2 (a division by zero in
*>   arithmetic-expression-1, §2002:7.2.5.1 SR1c "in such a way that a division by zero does not occur").
*> §2002:7.2.10.3 GR6 - "If the END-EVALUATE phrase is reached without any WHEN phrase evaluating to TRUE, or without
*>   encountering a WHEN OTHER phrase, all lines of text-1 associated with all WHEN phrases are omitted from the
*>   resultant text." Legs C (no TRUE WHEN, no WHEN OTHER) and D (no TRUE WHEN, WHEN OTHER present) satisfy its first
*>   disjunct on every reading. Leg E (a TRUE WHEN, no WHEN OTHER) is governed by §2002:7.2.10.3 GR4, "If a WHEN phrase
*>   evaluates to TRUE, all lines of text-1 associated with that WHEN phrase are included in the resultant text": GR4
*>   names exactly that branch, and GR6's second disjunct read alone would contradict it (it would leave GR4 no effect
*>   on any EVALUATE without WHEN OTHER), so the TRUE WHEN's text-1 is included.
*> EXPECTED OUTPUT, DERIVED:
*>   A-STD-ZERO    subject 10^30 * 100 + 9 - 10^30 * 100: 10^32 + 9 has 33 digits, truncated to 10^32; less 10^32 is 0;
*>                 WHEN 9 is FALSE, WHEN 0 TRUE (GR4a). Fails if the 31-digit operands are refused or the engine
*>                 keeps more than 32 digits (A-WRONG-NINE).
*>   B-THRU-ONE    subject 1; WHEN 2 / 3 * 3 THRU 10 / 4 - 1: 2 / 3 = 0.66...6 (32 sixes), times 3 = 1.99...98 cut to
*>                 32 digits, integer part 1; 10 / 4 = 2.5, less 1 = 1.5, integer part 1; 1 lies in 1 THRU 1 (GR4b).
*>                 Exact arithmetic gives 2 THRU 1, an empty range (B-WRONG-OTHER).
*>   C-AFTER       5 matches neither WHEN 1 nor WHEN 2 THRU 4, no WHEN OTHER: both text-1s omitted (GR6).
*>   D-OTHER       5 matches no WHEN: text-1 omitted (GR6), WHEN OTHER text-2 included (GR5).
*>   E-TRUE        4 THROUGH 6 holds 5, no WHEN OTHER: that WHEN's text-1 included (GR4), WHEN 1 THRU 3 omitted.
IDENTIFICATION DIVISION.
PROGRAM-ID. G2EVDA.
PROCEDURE DIVISION.
MAIN-PARA.
>>EVALUATE 1000000000000000000000000000000 * 100 + 9 - 1000000000000000000000000000000 * 100
>>WHEN 9
    DISPLAY "A-WRONG-NINE"
>>WHEN 0
    DISPLAY "A-STD-ZERO"
>>WHEN OTHER
    DISPLAY "A-WRONG-OTHER"
>>END-EVALUATE
>>EVALUATE 1
>>WHEN 2 / 3 * 3 THRU 10 / 4 - 1
    DISPLAY "B-THRU-ONE"
>>WHEN OTHER
    DISPLAY "B-WRONG-OTHER"
>>END-EVALUATE
>>EVALUATE 5
>>WHEN 1
    DISPLAY "C-WRONG-1"
>>WHEN 2 THRU 4
    DISPLAY "C-WRONG-2-4"
>>END-EVALUATE
    DISPLAY "C-AFTER"
>>EVALUATE 5
>>WHEN 1
    DISPLAY "D-WRONG-1"
>>WHEN 6 THRU 9
    DISPLAY "D-WRONG-6-9"
>>WHEN OTHER
    DISPLAY "D-OTHER"
>>END-EVALUATE
>>EVALUATE 5
>>WHEN 1 THRU 3
    DISPLAY "E-WRONG-1-3"
>>WHEN 4 THROUGH 6
    DISPLAY "E-TRUE"
>>END-EVALUATE
    GOBACK.
END PROGRAM G2EVDA.
*>--- test
*> id: g2ev21n1_cce_not_equal_symbol_refused
*> rules: [2002-SR-7.2.10.2-16]
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR16 - "Constant-conditional-expression-1 shall be formed in accordance with 7.2.7, Constant
*>   conditional expression." The 2002 relational operators (§2002:8.8.4.1.1.1, the relation of 7.2.7.1 SR1a) have no <>.
IDENTIFICATION DIVISION.
PROGRAM-ID. G2EVDN3.
PROCEDURE DIVISION.
>>EVALUATE TRUE
>>WHEN "A" <> "B"
    DISPLAY "T"
>>END-EVALUATE
    STOP RUN.
*>--- test
*> id: g2ev21n2_cce_xor_refused
*> rules: [2002-SR-7.2.10.2-16]
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR16 - "Constant-conditional-expression-1 shall be formed in accordance with 7.2.7, Constant
*>   conditional expression." The 2002 logical operators are AND, OR and NOT (§2002:8.8.4.2, 7.2.7.1 SR1d); XOR is none.
IDENTIFICATION DIVISION.
PROGRAM-ID. G2EVDN4.
PROCEDURE DIVISION.
>>EVALUATE TRUE
>>WHEN 1 = 1 XOR 1 = 2
    DISPLAY "T"
>>END-EVALUATE
    STOP RUN.
*>--- test
*> id: g2ev21n3_cce_alnum_greater_refused
*> rules: [2002-SR-7.2.10.2-16]
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR16 - "Constant-conditional-expression-1 shall be formed in accordance with 7.2.7, Constant
*>   conditional expression." §2002:7.2.7.1 SR1a: "If literals are specified and they are not numeric literals, the relational operator shall be 'IS [NOT] EQUAL TO' or 'IS [NOT] ='".
IDENTIFICATION DIVISION.
PROGRAM-ID. G2EVDN5.
PROCEDURE DIVISION.
>>EVALUATE TRUE
>>WHEN "A" > "B"
    DISPLAY "T"
>>END-EVALUATE
    STOP RUN.
*>--- test
*> id: g2ev21n4_cce_abbreviated_refused
*> rules: [2002-SR-7.2.10.2-16]
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR16 - "Constant-conditional-expression-1 shall be formed in accordance with 7.2.7, Constant
*>   conditional expression." §2002:7.2.7.1 SR1d: "Abbreviated combined relation conditions shall not be specified."
IDENTIFICATION DIVISION.
PROGRAM-ID. G2EVDN6.
PROCEDURE DIVISION.
>>EVALUATE TRUE
>>WHEN 1 = 1 OR 2
    DISPLAY "T"
>>END-EVALUATE
    STOP RUN.
*>--- test
*> id: g2ev21_cce_formation_truth
*> rules: [2002-SR-7.2.10.2-16, 2002-GR-7.2.10.3-8, 2002-GR-7.2.10.3-10, 2002-GR-7.2.10.3-9]
*> accept: [2002]
*> portable: unverified
*>---
*> §2002:7.2.10.2 SR16 - "Constant-conditional-expression-1 shall be formed in accordance with 7.2.7, Constant
*>   conditional expression." Legs S1-S4 write each 2002 7.2.7.1 SR1 form: a) a relation of literals or arithmetic
*>   expressions ("The operands shall be of the same category"; non-numeric literals compared only by IS [NOT] EQUAL TO),
*>   b) "A boolean condition as specified in 8.8.4.1.2, Boolean condition, in which all operands are boolean literals",
*>   c) a defined condition, d) a complex condition of AND, OR and NOT (§2002:8.8.4.2: "logical connectors (logical
*>   operators 'AND' and 'OR')"). The negatives beside this case refuse what 2002 7.2.7 does not form: g2ev21n1 (<>,
*>   absent from the 2002 relational operators of 8.8.4.1.1.1), g2ev21n2 (XOR, absent from 2002 8.8.4.2), g2ev21n3 (>
*>   between non-numeric literals, §2002:7.2.7.1 SR1a), g2ev21n4 (an abbreviated combined relation, §2002:7.2.7.1 SR1d
*>   "Abbreviated combined relation conditions shall not be specified").
*> §2002:7.2.10.3 GR8 - "For each WHEN phrase in turn, the constant-conditional-expression is evaluated in accordance
*>   with 7.2.7, Constant conditional expression. If a WHEN phrase evaluates to TRUE, all lines of text-1 associated
*>   with that WHEN phrase are included ... All lines of text-1 associated with other WHEN phrases of that EVALUATE
*>   directive and all lines of text-2 associated with a WHEN OTHER phrase are omitted". Its arithmetic is 2002
*>   7.2.5 (§2002:7.2.7.1 SR2), "Standard arithmetic shall be used for all arithmetic operations" (§2002:7.2.5.2 GR1).
*> §2002:7.2.10.3 GR10 - END-EVALUATE "reached without any WHEN phrase evaluating to TRUE, or without encountering a
*>   WHEN OTHER phrase": all text-1 omitted (legs H, I). Leg J (a TRUE WHEN, no WHEN OTHER) is governed by GR8's
*>   "If a WHEN phrase evaluates to TRUE, all lines of text-1 associated with that WHEN phrase are included", which
*>   names that branch; GR10's second disjunct read alone would leave GR8 no effect without a WHEN OTHER.
*> EXPECTED OUTPUT, DERIVED (G2EVDV defined as 3, G2EVDX never defined):
*>   S1-ALNUM-NE   "AB" = "ab" FALSE: comparison by "the binary value of each character's encoding" (§2002:7.2.7.2
*>                 GR2); "AB" IS NOT EQUAL TO "ab" TRUE.
*>   S2-NOTB0      B"0" FALSE (§2002:8.8.4.1.2.3 GR1: true "if the result of the expression is 1"); NOT B"0" TRUE
*>                 (GR2 "the reverse truth-value").
*>   S3-DEFINED    G2EVDX IS DEFINED FALSE; G2EVDX IS NOT DEFINED AND G2EVDV IS DEFINED TRUE (§2002:7.2.7.3.3 GR1, GR2).
*>   S4-COMPLEX    NOT 1 = 2 AND (3 > 4 OR 5 >= 5): TRUE AND (FALSE OR TRUE) is TRUE.
*>   G-STD-ONE     2 / 3 * 3 = 2 is FALSE: 2 / 3 * 3 is 1.99...9 truncated to 32 digits, integer part 1 (§2002:7.2.5.2
*>                 GR2); 2 / 3 * 3 = 1 TRUE: its text-1 included; the later TRUE WHEN 1 = 1 and WHEN OTHER omitted (GR8).
*>   H-AFTER       1 = 2 and 2 = 3 FALSE, no WHEN OTHER: all text-1 omitted (GR10).
*>   I-OTHER       "X" = "Y" FALSE: text-1 omitted (GR10), WHEN OTHER text-2 included (GR9).
*>   J-TRUE        1 = 2 FALSE, 2 = 2 TRUE, no WHEN OTHER: that WHEN's text-1 included (GR8).
IDENTIFICATION DIVISION.
PROGRAM-ID. G2EVDT.
PROCEDURE DIVISION.
MAIN-PARA.
>>DEFINE G2EVDV AS 3
>>EVALUATE TRUE
>>WHEN "AB" = "ab"
    DISPLAY "S1-WRONG-CASE"
>>WHEN "AB" IS NOT EQUAL TO "ab"
    DISPLAY "S1-ALNUM-NE"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN B"0"
    DISPLAY "S2-WRONG-B0"
>>WHEN NOT B"0"
    DISPLAY "S2-NOTB0"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN G2EVDX IS DEFINED
    DISPLAY "S3-WRONG-X"
>>WHEN G2EVDX IS NOT DEFINED AND G2EVDV IS DEFINED
    DISPLAY "S3-DEFINED"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN NOT 1 = 2 AND (3 > 4 OR 5 >= 5)
    DISPLAY "S4-COMPLEX"
>>WHEN OTHER
    DISPLAY "S4-WRONG-OTHER"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN 2 / 3 * 3 = 2
    DISPLAY "G-WRONG-EXACT"
>>WHEN 2 / 3 * 3 = 1
    DISPLAY "G-STD-ONE"
>>WHEN 1 = 1
    DISPLAY "G-WRONG-LATER-TRUE"
>>WHEN OTHER
    DISPLAY "G-WRONG-OTHER"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN 1 = 2
    DISPLAY "H-WRONG-1-2"
>>WHEN 2 = 3
    DISPLAY "H-WRONG-2-3"
>>END-EVALUATE
    DISPLAY "H-AFTER"
>>EVALUATE TRUE
>>WHEN "X" = "Y"
    DISPLAY "I-WRONG-XY"
>>WHEN OTHER
    DISPLAY "I-OTHER"
>>END-EVALUATE
>>EVALUATE TRUE
>>WHEN 1 = 2
    DISPLAY "J-WRONG-1-2"
>>WHEN 2 = 2
    DISPLAY "J-TRUE"
>>END-EVALUATE
    GOBACK.
END PROGRAM G2EVDT.
