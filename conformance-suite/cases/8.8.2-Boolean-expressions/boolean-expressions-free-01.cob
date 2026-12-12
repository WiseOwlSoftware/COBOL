*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1412-shift-only-condition-below-2023
*> rules: [GR-8.8.2-8]
*> portable: unverified
*>---
      *> kb/Work PB1412. ISO 1989:2023 8.8.2 rule 8: the boolean SHIFT operators are a COBOL-2023 introduction
      *> (Annex E.2), so a condition whose ONLY boolean operator is a shift - `IF A B-SHIFT-L 1 = B"1000"` - is
      *> refused below 2023 by the introduction gate (COBOL0900), as the COMPUTE form already was. The binder's
      *> discriminator now recognises the shift-only expression as the boolean expression it is, so the 2023
      *> positive pb1412_shift_only_boolean_conditions compiles and this program, at 2002 and 2014, is told which
      *> construct needs which edition. (Boolean data items need 2002, so 85 refuses it for other reasons.)
      *>   cite.py --check 8.8.2 "Boolean shift operations shall be performed without regard for the usage of
      *>     the first operand." -> OK 8)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       PROCEDURE DIVISION.
       MAIN.
           IF A B-SHIFT-L 1 = B"1000"
               DISPLAY "Y"
           ELSE
               DISPLAY "N"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1412-evaluate-boolean-expression-sign-partial
*> rules: [GR-8.8.2-8, FMT-14.9.13.2]
*> portable: unverified
*>---
      *> kb/Work PB1412. ISO 1989:2023 14.9.13.3 SR8 treats partial-expression-1 as the conditional expression that results
      *> from preceding it by the selection subject, and SR7 d) requires that expression to be well formed. `A B-AND C
      *> POSITIVE` is a sign condition whose operand is a BOOLEAN value, and 8.8.4.7.3 SR1 admits only "any single numeric
      *> data item ... or any form of arithmetic expression" there, so the boolean-expression-1 subject cannot take a
      *> sign partial-expression (COBOL2318, naming the rule).
      *>   cite.py --check 8.8.4.7.3 "Arithmetic-expression-1 shall be any single numeric data item described with a
      *>     usage other than a standard floating-point usage, or any form of arithmetic expression." -> OK 1)
      *>   cite.py --check 14.9.13.3 "If a selection object is specified by partial-expression-1, that selection object
      *>     is treated as though it were specified as condition-2" -> OK 8)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412NEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE A B-AND C
              WHEN POSITIVE DISPLAY "P"
              WHEN OTHER DISPLAY "O"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1412-evaluate-shift-object-below-2023
*> rules: [GR-8.8.2-8, FMT-14.9.13.2]
*> portable: unverified
*>---
      *> kb/Work PB1412. The OBJECT twin of pb1412-evaluate-shift-subject-below-2023: `WHEN A B-SHIFT-L 1` is
      *> [ NOT ] boolean-expression-2 of ISO 1989:2023 14.9.13.2, and the boolean shift operators are a COBOL-2023
      *> introduction (8.8.2 rule 8, Annex E.2), so it is refused below 2023 (COBOL0900) at the second EVALUATE site.
      *>   cite.py --check 8.8.2 "Boolean shift operations shall be performed without regard for the usage of
      *>     the first operand." -> OK 8)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412NEO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       01 E PIC 1(4) VALUE B"1000".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE E
              WHEN A B-SHIFT-L 1 DISPLAY "Y"
              WHEN OTHER DISPLAY "N"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1412-evaluate-shift-subject-below-2023
*> rules: [GR-8.8.2-8, FMT-14.9.13.2]
*> portable: unverified
*>---
      *> kb/Work PB1412. ISO 1989:2023 8.8.2 rule 8: the boolean SHIFT operators are a COBOL-2023 introduction
      *> (Annex E.2), so an EVALUATE whose selection SUBJECT is a boolean expression with a shift operator -
      *> `EVALUATE A B-SHIFT-L 1 WHEN B"1000"` (14.9.13.2's boolean-expression-1) - is refused below 2023 by the
      *> introduction gate (COBOL0900), as the IF and COMPUTE forms are. The EVALUATE subject and object are two more
      *> grammar sites that admit a boolean expression, gated by VersionConformancePass.VisitEvaluateSubject /
      *> VisitEvaluateWhenItem (BooleanExpressionGateSiteDriftTests derives the list from the grammar).
      *>   cite.py --check 8.8.2 "Boolean shift operations shall be performed without regard for the usage of
      *>     the first operand." -> OK 8)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412NES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE A B-SHIFT-L 1
              WHEN B"1000" DISPLAY "Y"
              WHEN OTHER DISPLAY "N"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1412_evaluate_boolean_expression_subject
*> rules: [GR-8.8.2-8, GR-14.9.13.4-3, FMT-14.9.13.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1412 - the EVALUATE boolean-expression SUBJECT. ISO 1989:2023 14.9.13.2 prints boolean-expression-1
      *> as a selection subject and Table 15 (14.9.13.3 SR10) has a Boolean-expression column; GR3 d) "Any selection
      *> subject in which boolean-expression-1 is specified is assigned a boolean value according to the rules for
      *> evaluating boolean expressions". The object B"1000" is a boolean expression too (Table 15: Boolean
      *> expression x Boolean expression is 'Y'), compared as boolean-expression-2.
      *>   cite.py --check 14.9.13.4 "Any selection subject in which boolean-expression-1 is specified is assigned
      *>     a boolean value according to the rules for evaluating boolean expressions." -> OK 3) d)
      *> A = 1100, C = 1010. A B-AND C = 1000, equal to B"1000": EV1-Y. A B-SHIFT-L 1 = 1000: EV2-Y (the shift
      *> operators are a 2023 introduction, so this is the 2023 leg; the 2002 leg is
      *> conformance-suite/cases/8.8.2-Boolean-expressions/pb1412_evaluate_boolean_expression_operands). A B-OR C = 1110, not B"1000": EV3-N.
      *> Before the fix each drew COBOL1511 + COBOL1634: the subject was parsed as a condition and held to the
      *> simple-boolean-condition length-1 rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412EVB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE A B-AND C
              WHEN B"1000" DISPLAY "EV1-Y"
              WHEN OTHER DISPLAY "EV1-N"
           END-EVALUATE.
           EVALUATE A B-SHIFT-L 1
              WHEN B"1000" DISPLAY "EV2-Y"
              WHEN OTHER DISPLAY "EV2-N"
           END-EVALUATE.
           EVALUATE A B-OR C
              WHEN B"1000" DISPLAY "EV3-Y"
              WHEN OTHER DISPLAY "EV3-N"
           END-EVALUATE.
           GOBACK.
END PROGRAM PB1412EVB.
*>--- test
*> id: boolean_shift
*> rules: [GR-8.8.2-8, GR-14.9.8.4-3, FMT-14.9.8.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:8.8.2 GR8 — boolean shift operators (COBOL-2023). Logical B-SHIFT-L/R fill boolean 0; circular
      *> B-SHIFT-LC/RC rotate. The result length = the first operand's length (rule 9). Annex A Table A.2 oracle
      *> (A = 1100): B-SHIFT-L 3 = 0000, B-SHIFT-R 3 = 0001, B-SHIFT-LC 3 = 0110, B-SHIFT-RC 3 = 1001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BSHIFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC 1(4) VALUE B"1100".
       01 R   PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = A B-SHIFT-L 3.
           DISPLAY "SL3=" R.
           COMPUTE R = A B-SHIFT-R 3.
           DISPLAY "SR3=" R.
           COMPUTE R = A B-SHIFT-LC 3.
           DISPLAY "SLC=" R.
           COMPUTE R = A B-SHIFT-RC 3.
           DISPLAY "SRC=" R.
           COMPUTE R = A B-SHIFT-L 1.
           DISPLAY "SL1=" R.
           GOBACK.
END PROGRAM BSHIFT.
*>--- test
*> id: pb1412_shift_only_boolean_conditions
*> rules: [GR-8.8.2-8, GR-8.8.2-9, GR-8.8.4.3.4-1, GR-8.8.4.3.4-2, FMT-8.8.4.3.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1412. ISO 1989:2023 8.8.2: a boolean expression is also "a boolean expression and an integer
      *> operand separated by a boolean shift operator" (rule 8, COBOL-2023), so a SHIFT-ONLY expression - no
      *> B-AND, B-OR, B-XOR or B-NOT anywhere in it - is a boolean expression, and 8.8.4.2.2 Format 2 (boolean
      *> relation) and 8.8.4.3 (simple boolean condition) take any boolean expression.
      *>   cite.py --check 8.8.2 "Boolean shift operations shall be performed without regard for the usage of
      *>     the first operand." -> OK 8)
      *> Rule 8 and 9 give the values (the result is as long as the FIRST operand; logical shifts fill boolean
      *> zero, circular shifts rotate). Every leg fails on the discriminator the binder used to apply, which named
      *> only the four 2002 operator tokens and so took each of these for a bare operand:
      *>   A = 1100.  A B-SHIFT-L 1 = 1000 = B"1000"                       -> Y1
      *>   F1 = 1.    F1 B-SHIFT-L 1 = 0 (shifted out), false                -> N2
      *>   BW = 1.    BW B-SHIFT-LC 1 = 1 (a circular shift of one position) -> T1
      *>              BW B-SHIFT-L 1 = 0 = B"0"                              -> T5
      *>              NOT of the condition BW B-SHIFT-LC 1 (true) is false   -> F3
      *>              (BW B-SHIFT-RC 1) is the same condition in parentheses -> T4
      *>   A B-SHIFT-R 1 = 0110 and BW B-SHIFT-LC 1 is true                  -> T6
      *>   B"1" B-SHIFT-L 1 = 0, F1 = 1, so unequal                          -> N7
      *> Rule 9 / rule 8, the two halves a relation makes observable: the result is as long as the FIRST item, and
      *> the shift is made without regard to that item's usage.
      *>   cite.py --check 8.8.2 "the operation shall proceed as though the shorter operand were extended on the
      *>     right by a sufficient number of boolean zeros" -> OK 9)
      *>   S2 = 10 (two positions). S2 B-SHIFT-LC 1 rotates TWO positions: 01. A comparison extends the shorter
      *>   operand on the right with zeros, so it equals B"01" (Y8) and does NOT equal B"000001" (N9, 010000 against
      *>   000001) - a shift made over a longer extended item would answer the opposite on both.
      *>   UB = 1100 as USAGE BIT: UB B-SHIFT-R 1 = 0110 whatever the usage                 -> Y10
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 1(4) VALUE B"1100".
       01 F1 PIC 1 VALUE B"1".
       01 BW PIC 1 VALUE B"1".
       01 S2 PIC 1(2) VALUE B"10".
       01 UB PIC 1(4) USAGE BIT VALUE B"1100".
       PROCEDURE DIVISION.
       MAIN.
           IF A B-SHIFT-L 1 = B"1000" DISPLAY "Y1" ELSE DISPLAY "N1".
           IF F1 B-SHIFT-L 1 DISPLAY "Y2" ELSE DISPLAY "N2".
           IF BW B-SHIFT-LC 1 DISPLAY "T1" ELSE DISPLAY "F1".
           IF BW B-SHIFT-L 1 = B"0" DISPLAY "T5" ELSE DISPLAY "F5".
           IF NOT BW B-SHIFT-LC 1 DISPLAY "T3" ELSE DISPLAY "F3".
           IF (BW B-SHIFT-RC 1) DISPLAY "T4" ELSE DISPLAY "F4".
           IF A B-SHIFT-R 1 = B"0110" AND BW B-SHIFT-LC 1
              DISPLAY "T6" ELSE DISPLAY "F6".
           IF B"1" B-SHIFT-L 1 = F1 DISPLAY "Y7" ELSE DISPLAY "N7".
           IF S2 B-SHIFT-LC 1 = B"01" DISPLAY "Y8" ELSE DISPLAY "N8".
           IF S2 B-SHIFT-LC 1 = B"000001" DISPLAY "Y9" ELSE DISPLAY "N9".
           IF UB B-SHIFT-R 1 = B"0110" DISPLAY "Y10" ELSE DISPLAY "N10".
           GOBACK.
END PROGRAM PB1412POS.
*>--- test
*> id: pb1412-evaluate-true-subject-wide-expression-object
*> rules: [GR-8.8.2-8, SR-14.9.13.3-6, SR-14.9.13.3-10, FMT-14.9.13.2]
*> portable: unverified
*>---
      *> kb/Work PB1412. The OBJECT twin of pb1412-evaluate-wide-expression-subject-true-object. ISO 1989:2023 14.9.13.3
      *> SR6 a) makes a boolean-expression selection object condition-2 only when it "results in one boolean character";
      *> A B-AND C over two PIC 1(4) items results in four (8.8.2 rule 10), so it stays boolean-expression-2 and Table
      *> 15 (SR10) leaves the TRUE-or-FALSE subject x Boolean-expression object cell BLANK: COBOL1634.
      *>   cite.py --check 14.9.13.3 "If the selection subject is TRUE or FALSE and the selection object is a boolean
      *>     expression that results in one boolean character" -> OK 6) a)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412NET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE TRUE
              WHEN A B-AND C DISPLAY "Y"
              WHEN OTHER DISPLAY "N"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1412-evaluate-wide-expression-subject-true-object
*> rules: [GR-8.8.2-8, SR-14.9.13.3-6, SR-14.9.13.3-10, FMT-14.9.13.2]
*> portable: unverified
*>---
      *> kb/Work PB1412. ISO 1989:2023 14.9.13.3 SR6 b) reclassifies a boolean-expression selection subject to a boolean
      *> CONDITION only when it "results in one boolean character". A B-AND C over two PIC 1(4) items results in FOUR
      *> (8.8.2 rule 10), so it stays boolean-expression-1, and SR10's Table 15 leaves the Boolean-expression subject x
      *> TRUE-or-FALSE object cell BLANK: a syntax-rule violation, so a compile-time COBOL1634 - and no second
      *> diagnostic about the word TRUE read as a condition. (The one-character spelling is legal and is pinned by
      *> conformance-suite/cases/8.8.2-Boolean-expressions/pb1412_evaluate_boolean_expression_operands.)
      *>   cite.py --check 14.9.13.3 "If the selection object is TRUE or FALSE and the selection subject is a boolean
      *>     expression that results in one boolean character" -> OK 6) b)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412NEW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE A B-AND C
              WHEN TRUE DISPLAY "T"
              WHEN OTHER DISPLAY "O"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1412_evaluate_boolean_expression_operands
*> rules: [GR-8.8.2-8, SR-14.9.13.3-6, SR-14.9.13.3-8, SR-14.9.13.3-10, GR-14.9.13.4-3, FMT-14.9.13.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1412 - the boolean-expression forms of an EVALUATE selection subject and selection object.
      *> ISO 1989:2023 14.9.13.2 prints boolean-expression-1 as a selection subject and [ NOT ] boolean-expression-2 as a
      *> selection object; 14.9.13.3 SR10 Table 15 has a Boolean-expression column and row; 14.9.13.4 GR3 d) "Any
      *> selection subject in which boolean-expression-1 is specified is assigned a boolean value according to the
      *> rules for evaluating boolean expressions" and GR4 a) 6. lowers a boolean-expression-2 pair to
      *> "selection-subject [NOT] = selection-object". The boolean operators are a COBOL-2002 introduction, so the
      *> introducing edition of this program is 2002 (the shift operators, a 2023 introduction, are in the 2023 golden
      *> pb1412_evaluate_boolean_expression_subject).
      *>   cite.py --check 14.9.13.4 "Any selection subject in which boolean-expression-1 is specified is assigned a
      *>     boolean value according to the rules for evaluating boolean expressions." -> OK 3) d)
      *>   cite.py --check 14.9.13.4 "If the selection object is identifier-2, literal-2, arithmetic-expression-2, or
      *>     boolean-expression-2, the pair is considered to be a conditional expression of the following form" -> OK 4) a) 6.
      *>   cite.py --check 14.9.13.3 "If the selection subject is other than TRUE or FALSE and the selection object is a
      *>     boolean expression that results in one boolean character, the selection object is treated as a boolean
      *>     expression and therefore boolean-expression-2." -> OK 6) c)
      *> A = 1100, C = 1010, E = 1000, F1 = 1, F0 = 0. A B-AND C = 1000, A B-OR C = 1110, A B-XOR C = 0110, B-NOT A = 0011.
      *>   O1  E = A B-AND C (1000)                      -> match      -> O1-Y
      *>   O2  E = NOT (A B-OR C) i.e. E <> 1110         -> match      -> O2-Y
      *>   B   A B-AND C against A B-OR C (1110) then A B-AND C (1000) -> second arm -> B2-Y
      *>   C   A B-AND C against 0000, 1111, 1000        -> third arm  -> C3-Y
      *>   D1  ALSO: 0110 = B"0110", F1 = B"1", TRUE = (F1 = B"1")     -> D1-Y
      *>   D2  ALSO: F1 = B"1", B-NOT A = B"0011"        -> D2-Y
      *>   E   SR6 a): TRUE subject, one-character object F1 B-AND F0 (0) is condition-2, false; F1 B-OR F0 (1) true
      *>         -> E2-Y
      *>   F   SR6 b): one-character subject F1 B-AND F0 (0) against TRUE / FALSE objects -> F2-F
      *>   G   SR6 b): F1 B-OR F0 (1) -> G1-T
      *>   H   SR6 d): one-character subject F1 B-OR F0 (1) against boolean literals B"0", B"1" -> H2-1
      *>   I   partial-expression "= B"1000"" spliced onto the subject A B-AND C (1000)         -> I1-Y
      *>   J   ANY pairs with a boolean-expression subject                                        -> J1-Y
      *>   K   a parenthesized boolean literal as subject and object                              -> K1-Y
      *>   L   a bare subject beside a later operator-bearing one                                 -> L1-Y
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1412EVO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(4) VALUE B"1100".
       01 C PIC 1(4) VALUE B"1010".
       01 E PIC 1(4) VALUE B"1000".
       01 F1 PIC 1 VALUE B"1".
       01 F0 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE E
              WHEN A B-AND C DISPLAY "O1-Y"
              WHEN OTHER DISPLAY "O1-N"
           END-EVALUATE.
           EVALUATE E
              WHEN NOT A B-OR C DISPLAY "O2-Y"
              WHEN OTHER DISPLAY "O2-N"
           END-EVALUATE.
           EVALUATE A B-AND C
              WHEN A B-OR C DISPLAY "B1-Y"
              WHEN A B-AND C DISPLAY "B2-Y"
              WHEN OTHER DISPLAY "B3-O"
           END-EVALUATE.
           EVALUATE A B-AND C
              WHEN B"0000" DISPLAY "C1-Y"
              WHEN B"1111" DISPLAY "C2-Y"
              WHEN B"1000" DISPLAY "C3-Y"
              WHEN OTHER DISPLAY "C4-O"
           END-EVALUATE.
           EVALUATE A B-XOR C ALSO F1 ALSO TRUE
              WHEN B"0110" ALSO B"1" ALSO F1 = B"1" DISPLAY "D1-Y"
              WHEN OTHER DISPLAY "D1-O"
           END-EVALUATE.
           EVALUATE F1 ALSO B-NOT A
              WHEN B"1" ALSO B"0011" DISPLAY "D2-Y"
              WHEN OTHER DISPLAY "D2-O"
           END-EVALUATE.
           EVALUATE TRUE
              WHEN F1 B-AND F0 DISPLAY "E1-Y"
              WHEN F1 B-OR F0 DISPLAY "E2-Y"
              WHEN OTHER DISPLAY "E3-O"
           END-EVALUATE.
           EVALUATE F1 B-AND F0
              WHEN TRUE DISPLAY "F1-T"
              WHEN FALSE DISPLAY "F2-F"
           END-EVALUATE.
           EVALUATE F1 B-OR F0
              WHEN TRUE DISPLAY "G1-T"
              WHEN FALSE DISPLAY "G2-F"
           END-EVALUATE.
           EVALUATE F1 B-OR F0
              WHEN B"0" DISPLAY "H1-0"
              WHEN B"1" DISPLAY "H2-1"
           END-EVALUATE.
           EVALUATE A B-AND C
              WHEN = B"1000" DISPLAY "I1-Y"
              WHEN OTHER DISPLAY "I1-O"
           END-EVALUATE.
           EVALUATE A B-AND C ALSO A
              WHEN ANY ALSO ANY DISPLAY "J1-Y"
           END-EVALUATE.
           EVALUATE (B"1")
              WHEN (B"1") DISPLAY "K1-Y"
              WHEN OTHER DISPLAY "K1-O"
           END-EVALUATE.
           EVALUATE A ALSO A B-AND C
              WHEN B"1100" ALSO B"1000" DISPLAY "L1-Y"
              WHEN OTHER DISPLAY "L1-O"
           END-EVALUATE.
           GOBACK.
END PROGRAM PB1412EVO.
*>--- test
*> id: pb1465_boolean_paren_after_operator
*> rules: [SR-8.8.2-1, SR-8.8.2-3, SR-8.8.2-6, GR-8.8.2-7, GR-8.8.4.3.4-1, GR-8.8.4.3.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1465 - a parenthesized boolean sub-expression may follow every binary boolean
      *> operator and B-NOT. ISO 1989:2023 8.8.2 GR6: "The permissible combinations of operands,
      *> operators, and parentheses in a boolean expression are specified in Table 4", whose rows
      *> "B-AND, B-OR, B-XOR" and "B-NOT" both mark "(" as a permissible second symbol.
      *> 8.8.4.3.4 GR1/GR2: the condition is true when the expression's value is 1, and NOT reverses
      *> it. Before the fix every leg below except the subscript control was COBOL0001: the lexer
      *> opened SUBSCRIPT mode at a "(" after B-OR / B-AND / B-XOR / B-NOT (user words at 85),
      *> although 8.9 reserves them from 2002 (8.3.2.1 GR1: reserved words shall not be user words).
      *> Expected values, derived (BW = 1, BZ = 0, BT = 0 1 0):
      *>  C1 BZ B-OR (BW B-AND BW)          0 OR 1          T
      *>  C2 B-NOT (BW B-XOR BZ)            NOT 1           F
      *>  C3 BW B-AND (BZ B-OR BZ)          1 AND 0         F
      *>  C4 BZ B-XOR (B-NOT BZ)            0 XOR 1         T
      *>  C5 BZ B-OR BT(2)                  0 OR 1          T  (a subscript still subscripts)
      *>  C6 BZ B-OR (BT(1) B-OR BT(2))     0 OR 1          T
      *>  K1 BZ B-OR (BW B-AND BW)          1
      *>  K2 B-NOT (BW B-XOR BZ)            0
      *>  K3 BW B-XOR (BW B-AND BZ)         1 XOR 0         1
      *>  K4 B-NOT (BZ B-OR (BZ B-AND BW))  NOT 0           1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1465BPO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BW PIC 1 USAGE BIT VALUE B"1".
       01 BZ PIC 1 USAGE BIT VALUE B"0".
       01 BR PIC 1 USAGE BIT.
       01 BTAB.
          05 BT PIC 1 USAGE BIT OCCURS 3.
       PROCEDURE DIVISION.
           MOVE B"0" TO BT(1).
           MOVE B"1" TO BT(2).
           MOVE B"0" TO BT(3).
           IF BZ B-OR (BW B-AND BW)
               DISPLAY "C1 T" ELSE DISPLAY "C1 F" END-IF.
           IF B-NOT (BW B-XOR BZ)
               DISPLAY "C2 T" ELSE DISPLAY "C2 F" END-IF.
           IF BW B-AND (BZ B-OR BZ)
               DISPLAY "C3 T" ELSE DISPLAY "C3 F" END-IF.
           IF BZ B-XOR (B-NOT BZ)
               DISPLAY "C4 T" ELSE DISPLAY "C4 F" END-IF.
           IF BZ B-OR BT(2)
               DISPLAY "C5 T" ELSE DISPLAY "C5 F" END-IF.
           IF BZ B-OR (BT(1) B-OR BT(2))
               DISPLAY "C6 T" ELSE DISPLAY "C6 F" END-IF.
           COMPUTE BR = BZ B-OR (BW B-AND BW).
           DISPLAY "K1 " BR.
           COMPUTE BR = B-NOT (BW B-XOR BZ).
           DISPLAY "K2 " BR.
           COMPUTE BR = BW B-XOR (BW B-AND BZ).
           DISPLAY "K3 " BR.
           COMPUTE BR = B-NOT (BZ B-OR (BZ B-AND BW)).
           DISPLAY "K4 " BR.
           GOBACK.
END PROGRAM PB1465BPO.
*>--- test
*> id: pb1413-shift-count-compound
*> rules: [SR-8.8.2-2, SR-8.8.2-5]
*> portable: unverified
*>---
      *> kb/Work PB1413 — ISO §2023:8.8.2 Table 4 permits exactly one symbol after a boolean shift operator, "Identifier
      *> or literal", and rule 5 makes it "an integer operand"; rule 2 then requires the expression to end there
      *> (or go on with a boolean operator or ')'). `A B-SHIFT-L 1 + 1` puts an arithmetic operator after the count,
      *> so it is not a boolean expression at all — COBOL1719, the Table 3 / Table 4 invalid-pair diagnostic. It
      *> compiled clean and shifted by 2: the grammar parses the count as a whole arithmetic expression and nothing
      *> narrowed it back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W66NSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC 1(4) VALUE B"1100".
       01 R   PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = A B-SHIFT-L 1 + 1.
           DISPLAY R.
           STOP RUN.
