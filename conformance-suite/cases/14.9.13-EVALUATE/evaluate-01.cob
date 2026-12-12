      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4224-literal-after-a-when-selection
      *> rules: [FMT-14.9.13.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4224 - after the selection object of a WHEN phrase
      *> a statement may begin, and a literal does not begin one. ISO
      *> 14.5.3.1 "A procedure division statement begins with the
      *> first word of the statement name" (cite.py --check 14.5.3.1
      *> -> OK). The sentence says so and lists nothing else: the
      *> position follows an operand, so it also takes what would
      *> lengthen the selection object (THRU, ALSO, an operator,
      *> 14.9.13.2), which the parser has left behind (review R1-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4224B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE W-N WHEN 1 5 END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: pb400_evaluate_signed_literal_operand
      *> rules: [GR-14.9.13.4-1, GR-14.9.13.4-4]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.13.4 GR1 — "If an operand of the EVALUATE statement consists of a
      *> single literal, that operand is treated as a literal, not as an expression" —
      *> read with §2023:8.3.3.3.2 SR2 — "A literal shall not contain more than one sign
      *> character.  If a sign is used, it shall appear as the leftmost character of the
      *> literal."  A literal is one contiguous character-string, so `-5` CONSISTS OF a
      *> single literal while the SEPARATED `- 5` is a unary operator applied to one and
      *> is an arithmetic expression.  The sign is the only difference between the two,
      *> and it changes the Table-15 column (kb/Work PB400: the signed form was
      *> classified as an expression on both sides).
      *>
      *> What that literal then MEANS against an alphanumeric operand is §2023:8.8.4.2.5:
      *> "The integer operand is treated as though it were moved, according to the rules
      *> of the MOVE statement, to an elementary data item of the same length in terms
      *> of character positions as the number of digits in the integer, and of the same
      *> class and usage as the alphanumeric or national operand" — and §2023:14.9.25.4 GR6a
      *> governs that move: "If the sending operand is described as being signed
      *> numeric, the operational sign is not moved."  So `-5` participates as the ONE
      *> character "5", never as the two characters "-5"; §2023:8.8.4.2.7 then space-extends
      *> the shorter operand.  The two MOVE lines at the end are the same rule stated
      *> directly, and they must agree with each other: a signed LITERAL and a signed
      *> ITEM of the same value move identically.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB400SLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A1 PIC X(1) VALUE "5".
       01 W-A2 PIC X(2) VALUE "-5".
       01 W-N  PIC S9   VALUE -5.
       01 W-R  PIC X(2) VALUE "-3".
       01 W-X2 PIC X(2) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
      *> identifier × literal = 'Y'.  -5 moves de-signed into ONE character position:
      *> "5" against "5" — equal length, equal characters.
           EVALUATE W-A1
               WHEN -5
                   DISPLAY "A1-EQ"
               WHEN OTHER
                   DISPLAY "A1-NE"
           END-EVALUATE.
      *> The same literal against the two characters "-5": "5" extends to "5 " and the
      *> first pair of unequal characters is '-' against '5' — NOT equal.  The written
      *> form of the literal is NOT what participates.
           EVALUATE W-A2
               WHEN -5
                   DISPLAY "A2-EQ"
               WHEN OTHER
                   DISPLAY "A2-NE"
           END-EVALUATE.
      *> Against a NUMERIC operand §2023:8.8.4.2.4 compares algebraic values, sign included.
           EVALUATE W-N
               WHEN -5
                   DISPLAY "N-EQ"
               WHEN OTHER
                   DISPLAY "N-NE"
           END-EVALUATE.
      *> The SEPARATED spelling is an arithmetic-expression object (Table 15 identifier
      *> × arithmetic-expression = 'Y') whose value is the same -5.
           EVALUATE W-N
               WHEN - 5
                   DISPLAY "N-EXPR-EQ"
               WHEN OTHER
                   DISPLAY "N-EXPR-NE"
           END-EVALUATE.
      *> A range's bounds are literals under the same rule (§2023:14.9.13.4 GR4a.5 gives
      *> subject >= left-part AND subject <= right-part).  Both bounds de-sign to "5"
      *> and "1"; "-3" is below "5 ", so the range does not contain it.
           EVALUATE W-R
               WHEN -5 THRU -1
                   DISPLAY "R-IN"
               WHEN OTHER
                   DISPLAY "R-OUT"
           END-EVALUATE.
      *> §2023:14.9.25.4 GR6a stated directly, for a literal and for an item of equal value.
           MOVE -5 TO W-X2.
           DISPLAY "MOVELIT[" W-X2 "]".
           MOVE W-N TO W-X2.
           DISPLAY "MOVEITM[" W-X2 "]".
           EXIT PROGRAM.
       END PROGRAM PB400SLIT.
      *>--- test
      *> id: pb842_evaluate_condition_subject
      *> rules: [GR-14.9.13.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB842 - AN EVALUATE SELECTION SUBJECT MAY BE ANY CONDITION (condition-1), NOT ONLY A CLASS TEST.
      *> Every expected line below is derived from the rule text, never from a run.
      *>
      *> ISO 14.9.13.2 - the selection-subject brace prints condition-1 beside identifier-1, literal-1,
      *>   arithmetic-expression-1, boolean-expression-1, TRUE and FALSE.
      *> ISO 14.9.13.4 GR3 - "At the beginning of the execution of the EVALUATE statement, each selection subject
      *>   is evaluated and assigned a value, a range of values, or a truth value", and GR3 e) - "Any selection
      *>   subject specified by condition-1 is assigned a truth value according to the rules for evaluating
      *>   conditional expressions".
      *> ISO 14.9.13.4 GR4 a) 4. - "If the selection object is either TRUE or FALSE, the selection subject is
      *>   condition-1. If the truth value of the selection subject and selection object match, the result of the
      *>   analysis is true."
      *> ISO 14.9.13.4 GR4 a) 3. - the same matching sentence for a condition-2 object (Table 15's
      *>   Condition x Condition cell).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC (W-N = 3, W-S = -2, W-NUM's content is "12A"):
      *> REL=T     W-N > 1 is true; the first arm's object FALSE does not match, the second arm's TRUE does.
      *> REL2=F    W-N < 1 is false; the FALSE arm matches.
      *> SIGN=T    W-S IS NEGATIVE is true (-2 < 0).
      *> CLS=F     W-NUM NUMERIC over the content "12A" is false (8.8.4.4) - the truth value is taken from the
      *>           item's CHARACTER CONTENT, never from a normalized numeric copy of it.
      *> AND=F     W-N > 1 AND W-N < 3 is false (3 < 3 is false).
      *> NOTP=F    NOT (W-N = 3) is false.
      *> ABBR=T    W-N = 1 OR 3 is the abbreviated combined relation W-N = 1 OR W-N = 3 (8.8.4.12), true.
      *> CC=MATCH  subject W-N = 3 is true, object W-S < 0 is true: the truth values match (GR4 a) 3.).
      *> ALSO=A2   subject 1 (W-N > 2) is true, subject 2 is the value -2: arm 1 fails on its first pair
      *>           (FALSE vs true), arm 2 matches both pairs (TRUE vs true, -2 = -2).
      *> ANY=Y     an ANY object matches whatever the subject's truth value is (GR4 a) 1.).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB842CSUBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 3.
       01 W-S PIC S9 VALUE -2.
       01 W-AN PIC X(3) VALUE "12A".
       01 W-NUM REDEFINES W-AN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE W-N > 1
               WHEN FALSE DISPLAY "REL=F"
               WHEN TRUE DISPLAY "REL=T"
           END-EVALUATE.
           EVALUATE W-N < 1
               WHEN TRUE DISPLAY "REL2=T"
               WHEN FALSE DISPLAY "REL2=F"
           END-EVALUATE.
           EVALUATE W-S IS NEGATIVE
               WHEN FALSE DISPLAY "SIGN=F"
               WHEN TRUE DISPLAY "SIGN=T"
           END-EVALUATE.
           EVALUATE W-NUM NUMERIC
               WHEN TRUE DISPLAY "CLS=T"
               WHEN FALSE DISPLAY "CLS=F"
           END-EVALUATE.
           EVALUATE W-N > 1 AND W-N < 3
               WHEN TRUE DISPLAY "AND=T"
               WHEN FALSE DISPLAY "AND=F"
           END-EVALUATE.
           EVALUATE NOT (W-N = 3)
               WHEN TRUE DISPLAY "NOTP=T"
               WHEN FALSE DISPLAY "NOTP=F"
           END-EVALUATE.
           EVALUATE W-N = 1 OR 3
               WHEN FALSE DISPLAY "ABBR=F"
               WHEN TRUE DISPLAY "ABBR=T"
           END-EVALUATE.
           EVALUATE W-N = 3
               WHEN W-S < 0 DISPLAY "CC=MATCH"
               WHEN OTHER DISPLAY "CC=NOMATCH"
           END-EVALUATE.
           EVALUATE W-N > 2 ALSO W-S
               WHEN FALSE ALSO ANY DISPLAY "ALSO=A1"
               WHEN TRUE ALSO -2 DISPLAY "ALSO=A2"
               WHEN OTHER DISPLAY "ALSO=A3"
           END-EVALUATE.
           EVALUATE W-N > 5
               WHEN ANY DISPLAY "ANY=Y"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM PB842CSUBJ.
      *>--- test
      *> id: pb3974_evaluate_expression_subject_width
      *> rules: [GR-14.9.13.4-3, GR-14.9.13.4-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3974 - AN ARITHMETIC-EXPRESSION SELECTION SUBJECT IS HELD AT THE
      *> WIDTH OF ITS VALUE.  ISO 14.9.13.4 GR3 c) - "Any selection subject specified
      *> by arithmetic-expression-1 is assigned a numeric value according to the rules
      *> for evaluating an arithmetic expression" - and GR4 a) 6. compares that value
      *> with each selection object as "selection-subject = selection-object" (a range
      *> object as GR4 a) 5.'s ">= left-part AND <= right-part"), so the value held at
      *> the beginning of the statement must be the number the expression yields, to
      *> every digit.  The implementor's intermediate result item that holds it
      *> (14.9.25.4 GR1's "temp") used to be one fixed S9(21)V9(17) item, which kept 21
      *> of a product's integer digits and 17 of its fraction digits.
      *>
      *> Every value is a product or sum of the items below, so each expected line is
      *> exact arithmetic, never a run:  A = B = C = 9999999999 (10 digits), BIG =
      *> 999999999999999 (15 digits), N1 = -BIG, SM = 0.000000000001 (12 fraction
      *> digits).  Each EVALUATE reads its subject at TWO or more WHENs, so the subject
      *> is held, and its first WHEN is a value the subject is NOT equal to but which
      *> the truncated hold WOULD equal, or a WHEN that discriminates by one unit.
      *>
      *> S1  A * B * C is 30 integer digits.  WHEN 1 is false; WHEN A * B * C is true
      *>     (the held value is the product).  Truncated to 21 digits it was not.
      *> S2  BIG * BIG is 30 integer digits; WHEN BIG * BIG - 1 is false by one unit,
      *>     WHEN BIG * BIG + 0 is true.
      *> S3  N1 * BIG is the negative product - the sign survives the hold.
      *> S4  SM * SM is 1E-24, 24 fraction digits.  WHEN 0 is FALSE (1E-24 is not 0),
      *>     WHEN SM * SM is true.  Held at 17 fraction digits it was 0 and took WHEN 0.
      *> S5  BIG * BIG + BIG * BIG is 31 digits: WHEN 1 false, the same sum true.
      *> S6  Two subjects: A * B * C ALSO SM * SM paired with WHEN A * B * C ALSO
      *>     SM * SM - both held, both true.
      *> S7  A range object reads the subject twice (GR4 a) 5.): A * B * C is NOT in
      *>     0 THRU A * B * C - 1 and IS in A * B * C THRU A * B * C + 1.
      *> S8  BIG * BIG * ONE9 has an UPPER BOUND of 39 digits (15 + 15 + 9), past the 38-digit
      *>     scaled carrier, though its value (ONE9 = 1) is the 30-digit BIG * BIG.  The bound
      *>     is not the value, so the hold keeps the carrier's 38 digits and holds it whole:
      *>     WHEN 1 is false, WHEN BIG * BIG * ONE9 is true.
      *> S9  A NEGATIVE control: A * B * C is not A * B * C - 1 or + 1, so the last
      *>     WHEN OTHER is taken - an exact hold does not make unequal values equal.
      *> The past-carrier bounds with a wide fraction are in
      *> pb3974_expression_subject_past_carrier_fraction (they need 19+ digit items).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3974EV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(10) VALUE 9999999999.
       01 B    PIC 9(10) VALUE 9999999999.
       01 C    PIC 9(10) VALUE 9999999999.
       01 BIG  PIC 9(15) VALUE 999999999999999.
       01 N1   PIC S9(15) VALUE -999999999999999.
       01 SM   PIC V9(12) VALUE 0.000000000001.
       01 ONE9 PIC 9(9) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE A * B * C
              WHEN 1
                 DISPLAY "S1=WHEN-1"
              WHEN A * B * C
                 DISPLAY "S1=EXACT"
              WHEN OTHER
                 DISPLAY "S1=OTHER"
           END-EVALUATE
           EVALUATE BIG * BIG
              WHEN BIG * BIG - 1
                 DISPLAY "S2=MINUS-1"
              WHEN BIG * BIG + 0
                 DISPLAY "S2=EXACT"
              WHEN OTHER
                 DISPLAY "S2=OTHER"
           END-EVALUATE
           EVALUATE N1 * BIG
              WHEN 1
                 DISPLAY "S3=WHEN-1"
              WHEN N1 * BIG
                 DISPLAY "S3=EXACT"
              WHEN OTHER
                 DISPLAY "S3=OTHER"
           END-EVALUATE
           EVALUATE SM * SM
              WHEN 0
                 DISPLAY "S4=WHEN-0"
              WHEN SM * SM
                 DISPLAY "S4=EXACT"
              WHEN OTHER
                 DISPLAY "S4=OTHER"
           END-EVALUATE
           EVALUATE BIG * BIG + BIG * BIG
              WHEN 1
                 DISPLAY "S5=WHEN-1"
              WHEN BIG * BIG + BIG * BIG
                 DISPLAY "S5=EXACT"
              WHEN OTHER
                 DISPLAY "S5=OTHER"
           END-EVALUATE
           EVALUATE A * B * C ALSO SM * SM
              WHEN 1 ALSO ANY
                 DISPLAY "S6=WHEN-1"
              WHEN A * B * C ALSO SM * SM
                 DISPLAY "S6=EXACT"
              WHEN OTHER
                 DISPLAY "S6=OTHER"
           END-EVALUATE
           EVALUATE A * B * C
              WHEN 0 THRU A * B * C - 1
                 DISPLAY "S7=LOW-RANGE"
              WHEN A * B * C THRU A * B * C + 1
                 DISPLAY "S7=EXACT"
              WHEN OTHER
                 DISPLAY "S7=OTHER"
           END-EVALUATE
           EVALUATE BIG * BIG * ONE9
              WHEN 1
                 DISPLAY "S8=WHEN-1"
              WHEN BIG * BIG * ONE9
                 DISPLAY "S8=EXACT"
              WHEN OTHER
                 DISPLAY "S8=OTHER"
           END-EVALUATE
           EVALUATE A * B * C
              WHEN A * B * C - 1
                 DISPLAY "S9=MINUS-1"
              WHEN A * B * C + 1
                 DISPLAY "S9=PLUS-1"
              WHEN OTHER
                 DISPLAY "S9=OTHER"
           END-EVALUATE
           EXIT PROGRAM.
       END PROGRAM PB3974EV.
      *>--- test
      *> id: pb3974_expression_subject_past_carrier_fraction
      *> rules: [GR-14.9.13.4-3, GR-14.9.13.4-4]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB3974 (branch review round 1, R1-1) - AN ARITHMETIC-EXPRESSION SELECTION
      *> SUBJECT WHOSE DIGIT BOUND PASSES THE 38-DIGIT SCALED CARRIER IS HELD WITH THE
      *> INTEGER DIGITS ITS VALUE NEEDS.  ISO 14.9.13.4 GR3 c): "Any selection subject
      *> specified by arithmetic-expression-1 is assigned a numeric value according to the
      *> rules for evaluating an arithmetic expression", and GR4 a) 6. compares that value
      *> with each selection object.  The bound of a product is the sum of its operands'
      *> integer digits and of their scales, an upper bound and not the value; the hold is
      *> a superset of the S9(21)V9(17) item it replaced on both axes, so the value is
      *> kept whenever that item kept it.
      *>
      *> S1  P * Q, P and Q PIC 9V9(19) holding 3 and 4, is bounded by 2 integer + 38
      *>     fraction digits.  The value is 12: WHEN 2 is false (a hold that cut the
      *>     integer part to keep all 38 fraction digits held 2 and took it), WHEN P * Q
      *>     is true.
      *> S2  CC * DD, both PIC 9(10)V9(15) holding 12345 and 10000, is bounded by 20 + 30
      *>     digits.  The value is 123450000: WHEN 23450000 (the value cut to 8 integer
      *>     digits) is false, WHEN CC * DD is true.
      *> S3  The same P * Q read by a range object: 12 is in 2 THRU P * Q and not in
      *>     13 THRU 20.
      *> S4  AA * BB, both PIC 9(15)V9(12) holding 1.000000000001 and 1, is bounded by
      *>     30 + 24 digits, so the hold is the S9(21)V9(17) item itself: the fraction
      *>     floor is that item's 17 digits (branch review round 2, R2-1, where a floor of
      *>     9 held S9(29)V9(9)).  The value is 1.000000000001: WHEN 1 (the value cut to
      *>     9 fraction digits) is false, WHEN 1.000000000001 is true.
      *> S5  EE * FF, the same 30 + 24 bound holding 0.000000000001 and 0.00001.  The
      *>     value is 0.00000000000000001, its 17th fraction digit the floor's last:
      *>     WHEN 0 (any shorter fraction) is false, WHEN EE * FF is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3974PF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P    PIC 9V9(19) VALUE 3.
       01 Q    PIC 9V9(19) VALUE 4.
       01 CC   PIC 9(10)V9(15) VALUE 12345.
       01 DD   PIC 9(10)V9(15) VALUE 10000.
       01 AA   PIC 9(15)V9(12) VALUE 1.000000000001.
       01 BB   PIC 9(15)V9(12) VALUE 1.
       01 EE   PIC 9(15)V9(12) VALUE 0.000000000001.
       01 FF   PIC 9(15)V9(12) VALUE 0.00001.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE P * Q
              WHEN 2
                 DISPLAY "S1=CUT-2"
              WHEN P * Q
                 DISPLAY "S1=EXACT"
              WHEN OTHER
                 DISPLAY "S1=OTHER"
           END-EVALUATE
           EVALUATE CC * DD
              WHEN 23450000
                 DISPLAY "S2=CUT"
              WHEN CC * DD
                 DISPLAY "S2=EXACT"
              WHEN OTHER
                 DISPLAY "S2=OTHER"
           END-EVALUATE
           EVALUATE P * Q
              WHEN 13 THRU 20
                 DISPLAY "S3=HIGH"
              WHEN 2 THRU P * Q
                 DISPLAY "S3=EXACT"
              WHEN OTHER
                 DISPLAY "S3=OTHER"
           END-EVALUATE
           EVALUATE AA * BB
              WHEN 1
                 DISPLAY "S4=CUT-TO-1"
              WHEN 1.000000000001
                 DISPLAY "S4=EXACT"
              WHEN OTHER
                 DISPLAY "S4=OTHER"
           END-EVALUATE
           EVALUATE EE * FF
              WHEN 0
                 DISPLAY "S5=CUT-TO-0"
              WHEN EE * FF
                 DISPLAY "S5=EXACT"
              WHEN OTHER
                 DISPLAY "S5=OTHER"
           END-EVALUATE
           GOBACK.
       END PROGRAM PB3974PF.
      *>--- test
      *> id: pb394_sending_value_evaluated_once_85
      *> rules: [GR-14.9.13.4-3, GR-14.9.25.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB394 - THE SENDING VALUE IS EVALUATED ONCE. Two verbs, one rule, and every expected line
      *> below is derived from the rule text, never from a run.
      *>
      *> ISO 14.9.25.4 GR1 (MOVE) - "If identifier-1 is reference-modified, subscripted, or is a
      *>   function-identifier, the reference modifier, subscript, or function-identifier is evaluated only once,
      *>   immediately before data is moved to the first of the receiving operands", and the rule writes the
      *>   required shape out as an equivalence: "The result of the statement / MOVE a (b) TO b, c (b) / is
      *>   equivalent to: / MOVE a (b) TO temp / MOVE temp TO b / MOVE temp to c (b) / where 'temp' is an
      *>   intermediate result item provided by the implementor."
      *> ISO 14.9.25.4 GR1 also - "Item identification for identifier-2 is performed immediately before the data
      *>   is moved to the respective data item" (the RECEIVER half, which must NOT be frozen).
      *> ISO 14.9.13.4 GR3 (EVALUATE) - "At the beginning of the execution of the EVALUATE statement, each
      *>   selection subject is evaluated and assigned a value, a range of values, or a truth value."
      *> ISO 14.9.13.4 GR4 a) 5. - a range object pairs the ONE subject value against BOTH bounds:
      *>   "selection-subject >= left-part AND selection-subject <= right-part".
      *> ISO 15.75.3 r3 / 15.75.4 r2 - "If a subsequent reference specifies argument-1, a new sequence of
      *>   pseudo-random numbers is started" and "For a given seed value on a given implementation, the sequence
      *>   of pseudo-random numbers will always be the same". The function cases below therefore compare a
      *>   RE-SEEDED run against a control instead of asserting any particular pseudo-random value: the golden
      *>   pins the RULE, not this implementation's sequence.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *>
      *> GR1-EX-B / GR1-EX-C5   The standard's own example with A(1..5) = 1,2,5,4,9 and B = 3.
      *>                        temp = A(3) = 5; MOVE temp TO B makes B = 5; MOVE temp TO C(B) identifies C(5)
      *>                        with the NEW B and stores the TEMP, so C(5) = 5 => B=5, C5=    5.
      *>                        (Re-reading A(B) after the first store gives A(5) = 9 - the defect.)
      *> GR1-RECV-K / -T3       The receiver half, which stays as it is: MOVE 3 TO K, T(K) with K = 1 stores
      *>                        K = 3 and then identifies T(K) with the NEW K, so T(3) = 3.
      *> GR1-OVER-G / -R        W-G = "ABCDEF"; MOVE W-G TO G2, W-R1. temp holds "ABCDEF"; the first store puts
      *>                        the temp's leading three characters in G2, making W-G "ABCABC"; the second store
      *>                        moves the TEMP, so W-R1 = "ABCDEF". The sending operand overlaps a receiver -
      *>                        the equivalence is what makes the second receiver's value independent of the
      *>                        first store.
      *> GR1-REFMOD-P / -R      W-S = "123456", W-P = 1; MOVE W-S(W-P:2) TO W-P, W-RM2. The reference modifier
      *>                        is evaluated once, so temp = "12"; MOVE temp TO W-P treats the alphanumeric
      *>                        sender as an unsigned integer (14.9.25.3 Table 16) and the one-digit receiver
      *>                        keeps the low-order digit => W-P = 2; MOVE temp TO W-RM2 = "12". Re-evaluating
      *>                        the modifier would read W-S(2:2) = "23".
      *> GR1-FN                 COMPUTE F1 F2 = FUNCTION RANDOM (kb/Work PB5108: X3.23-1985 Amendment 1 admits
      *>                        a numeric function only in an arithmetic expression, IV 4.3.8.3.3 SR4, so it is
      *>                        no MOVE sender at 85) - the one expression is evaluated once and stored in both
      *>                        receivers, so the two hold the SAME value: SAME.
      *> GR1-ODO-J1 / -J2       THE INTERMEDIATE MUST NOT CHANGE THE SENDER'S LENGTH. ODO-E(1..5) = 1,2,5,4,9
      *>                        with N = 3, so 13.18.38.4 GR8 a) - data-name-1 is outside the group, so "only
      *>                        that part of the table area that is specified by the value of the data item
      *>                        referenced by data-name-1 at the start of the operation will be used" - makes the
      *>                        sending operand the three character positions "125". 13.18.34.4 GR1 right-aligns
      *>                        a shorter sender in a JUSTIFIED receiver with space fill on the left, so a PIC
      *>                        X(5) JUSTIFIED receiver holds "  125" - and 14.9.25.4 GR1's equivalence is a
      *>                        result equivalence, so the ONE-receiver and the TWO-receiver statements must
      *>                        agree: J1 = J2 = "  125". An intermediate result item of the group's MAXIMUM
      *>                        extent would give the second one "125  ".
      *> GR1-ODO-N / -J3        THE DISCRIMINATING CASE: data-name-1 IS a receiving operand. With N = 3 the
      *>                        sending operand is "125" (three positions, 13.18.38.4 GR8 a). The receivers are
      *>                        stored "in the order specified" (14.9.25.4 GR1): N first - a group sender makes
      *>                        this GR4's "alphanumeric to alphanumeric elementary move", so the one-character
      *>                        receiving area takes the leading character and N = 1 - and J3 second. "The
      *>                        length of the data item referenced by identifier-1 is evaluated only once,
      *>                        immediately before the data is moved to the first of the receiving operands",
      *>                        and "the evaluation of the length of identifier-1 or identifier-2 may be
      *>                        affected by the DEPENDING ON phrase of the OCCURS clause" - so the second store
      *>                        still sends three positions, right-aligned by 13.18.34.4 GR1: J3 = "  125".
      *>                        Re-reading the length after the first store sends ONE position, "    1".
      *> GR3-BRANCH             The same seeded sequence drives a DATA-ITEM subject and a FUNCTION subject over
      *>                        identical WHEN phrases. GR3 assigns the subject one value at the beginning of
      *>                        the statement, so both must select the same WHEN phrase: SAME.
      *> GR3-COUNT              After each EVALUATE the next number of the sequence is read. The function
      *>                        subject is evaluated ONCE, so exactly one number is consumed by the statement
      *>                        and the two reads are equal: ONE. (Re-evaluating the subject per relational use
      *>                        consumes one per WHEN and two per THRU arm.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB394SEND85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A.
          05 A            PIC 9 OCCURS 5 TIMES.
       01 W-C.
          05 C            PIC 9(5) OCCURS 5 TIMES.
       01 B              PIC 9.
       01 W-T.
          05 T            PIC 9(3) OCCURS 5 TIMES.
       01 K              PIC 9.
       01 W-G.
          05 G1           PIC X(3).
          05 G2           PIC X(3).
       01 W-R1           PIC X(6).
       01 W-S            PIC X(6) VALUE "123456".
       01 W-P            PIC 9 VALUE 1.
       01 W-RM2          PIC X(2).
       01 F0             PIC 9V9(6).
       01 F1             PIC 9V9(6).
       01 F2             PIC 9V9(6).
       01 E-SUBJ         PIC 9V9(6).
       01 E-CTRL-BR      PIC X(5).
       01 E-TEST-BR      PIC X(5).
       01 E-CTRL-NEXT    PIC 9V9(6).
       01 E-TEST-NEXT    PIC 9V9(6).
       01 N              PIC 9 VALUE 3.
       01 ODO-G.
          05 ODO-E        PIC 9 OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 Z              PIC X(5) VALUE SPACES.
       01 J1             PIC X(5) JUSTIFIED RIGHT.
       01 J2             PIC X(5) JUSTIFIED RIGHT.
       01 J3             PIC X(5) JUSTIFIED RIGHT.
       01  B-E PIC X.
       01  C-E1 PIC ZZZZ9.
       01  K-E PIC X.
       01  T-E1 PIC ZZ9.
       01  W-P-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 1 TO A(1)
           MOVE 2 TO A(2)
           MOVE 5 TO A(3)
           MOVE 4 TO A(4)
           MOVE 9 TO A(5)
           MOVE 3 TO B
           MOVE A(B) TO B, C(B)
           MOVE B TO B-E
           DISPLAY "GR1-EX-B=" B-E
           MOVE C (5) TO C-E1
           DISPLAY "GR1-EX-C5=" C-E1

           MOVE 1 TO K
           MOVE 3 TO K, T(K)
           MOVE K TO K-E
           DISPLAY "GR1-RECV-K=" K-E
           MOVE T (3) TO T-E1
           DISPLAY "GR1-RECV-T3=" T-E1

           MOVE "ABCDEF" TO W-G
           MOVE W-G TO G2, W-R1
           DISPLAY "GR1-OVER-G=" W-G
           DISPLAY "GR1-OVER-R=" W-R1

           MOVE W-S(W-P:2) TO W-P, W-RM2
           MOVE W-P TO W-P-E
           DISPLAY "GR1-REFMOD-P=" W-P-E
           DISPLAY "GR1-REFMOD-R=" W-RM2

           COMPUTE F0 = FUNCTION RANDOM(1)
           COMPUTE F1 F2 = FUNCTION RANDOM
           IF F1 = F2
              DISPLAY "GR1-FN=SAME"
           ELSE
              DISPLAY "GR1-FN=DIFFERENT"
           END-IF

           MOVE 5 TO N
           MOVE 1 TO ODO-E(1)
           MOVE 2 TO ODO-E(2)
           MOVE 5 TO ODO-E(3)
           MOVE 4 TO ODO-E(4)
           MOVE 9 TO ODO-E(5)
           MOVE 3 TO N
           MOVE ODO-G TO J1
           MOVE ODO-G TO J2, Z
           DISPLAY "GR1-ODO-J1=[" J1 "]"
           DISPLAY "GR1-ODO-J2=[" J2 "]"

           MOVE 3 TO N
           MOVE ODO-G TO N, J3
           MOVE N TO N-E
           DISPLAY "GR1-ODO-N=" N-E
           DISPLAY "GR1-ODO-J3=[" J3 "]"

           COMPUTE F0 = FUNCTION RANDOM(1)
           COMPUTE E-SUBJ = FUNCTION RANDOM
           EVALUATE E-SUBJ
              WHEN 0 THRU 0.25
                 MOVE "BAND1" TO E-CTRL-BR
              WHEN 0.25 THRU 0.5
                 MOVE "BAND2" TO E-CTRL-BR
              WHEN OTHER
                 MOVE "BAND3" TO E-CTRL-BR
           END-EVALUATE
           COMPUTE E-CTRL-NEXT = FUNCTION RANDOM

           COMPUTE F0 = FUNCTION RANDOM(1)
           EVALUATE FUNCTION RANDOM
              WHEN 0 THRU 0.25
                 MOVE "BAND1" TO E-TEST-BR
              WHEN 0.25 THRU 0.5
                 MOVE "BAND2" TO E-TEST-BR
              WHEN OTHER
                 MOVE "BAND3" TO E-TEST-BR
           END-EVALUATE
           COMPUTE E-TEST-NEXT = FUNCTION RANDOM

           IF E-TEST-BR = E-CTRL-BR
              DISPLAY "GR3-BRANCH=SAME"
           ELSE
              DISPLAY "GR3-BRANCH=DIFFERENT"
           END-IF
           IF E-TEST-NEXT = E-CTRL-NEXT
              DISPLAY "GR3-COUNT=ONE"
           ELSE
              DISPLAY "GR3-COUNT=MANY"
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB394SEND85.
      *>--- test
      *> id: pb5183_unreached_object_not_evaluated
      *> rules: [GR-14.9.13.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5183. §2023:14.9.13.4 GR4: the WHEN phrases are
      *> analyzed in turn, and "If the result of the analysis is false
      *> for any pair in a WHEN phrase, no more pairs in that WHEN phrase
      *> are evaluated"; a phrase after the selected one is not analyzed
      *> at all. RANDOM (§2023:15.75.3 AR5): "subsequent references
      *> without specifying argument-1 return the next number in the
      *> current sequence". Each case seeds 7, then the EVALUATE holds an
      *> object RANDOM (5) the analysis never reaches, then one RANDOM
      *> follows: the seed-7 sequence continues, so it is not R1 (the
      *> second number of the seed-5 sequence): SKIPPED, five times
      *> (a later phrase, the pair after a false one, a THROUGH bound, a
      *> condition object, a reference modifier). The 1985 rule evaluates
      *> every object (cases/VI.6.13@1985-EVALUATE-STATEMENT/
      *> pb5183_every_object_evaluated_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5183B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 1.
       01  R1  PIC 9V9(6).
       01  R2  PIC 9V9(6).
       01  C   PIC X VALUE "A".
       01  AX  PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION RANDOM (5).
           COMPUTE R1 = FUNCTION RANDOM.
           COMPUTE R2 = FUNCTION RANDOM (7).
           EVALUATE N
               WHEN 1 CONTINUE
               WHEN FUNCTION RANDOM (5) + 5 DISPLAY "WRONG"
           END-EVALUATE.
           PERFORM CHECK-PARA.
           COMPUTE R2 = FUNCTION RANDOM (7).
           EVALUATE N ALSO N
               WHEN 2 ALSO FUNCTION RANDOM (5) DISPLAY "WRONG"
               WHEN OTHER CONTINUE
           END-EVALUATE.
           PERFORM CHECK-PARA.
           COMPUTE R2 = FUNCTION RANDOM (7).
           EVALUATE N
               WHEN 1 CONTINUE
               WHEN 0 THRU FUNCTION RANDOM (5) DISPLAY "WRONG"
           END-EVALUATE.
           PERFORM CHECK-PARA.
           COMPUTE R2 = FUNCTION RANDOM (7).
           EVALUATE TRUE
               WHEN N = 1 CONTINUE
               WHEN FUNCTION RANDOM (5) > 2 DISPLAY "WRONG"
           END-EVALUATE.
           PERFORM CHECK-PARA.
           COMPUTE R2 = FUNCTION RANDOM (7).
           EVALUATE C
               WHEN "A" CONTINUE
               WHEN AX (FUNCTION INTEGER (FUNCTION RANDOM (5)) + 1:1)
                   DISPLAY "WRONG"
           END-EVALUATE.
           PERFORM CHECK-PARA.
           GOBACK.
       CHECK-PARA.
           COMPUTE R2 = FUNCTION RANDOM.
           IF R1 = R2 DISPLAY "EVALUATED"
           ELSE DISPLAY "SKIPPED".
       END PROGRAM PB5183B.
      *>--- test
      *> id: pb2722_evaluate_object_not_ownership
      *> rules: [GR-14.9.13.4-4, FMT-14.9.13.2]
      *> accept: [85]
      *>---
      *> kb/Work PB2722 - WHOSE NOT IS IT? ISO 1989:2023 14.9.13.2 prints the bracketed NOT on five selection-object
      *> alternatives only; the figure note: "The bracketed `NOT` applies only to the first five alternatives, exactly
      *> as stacked" (identifier-2, literal-2, arithmetic-expression-2, boolean-expression-2, range-expression).
      *> condition-2 owns its own leading NOT - a negated condition, 8.8.4.10.1 "A condition is negated by use of the
      *> logical operator 'NOT'" - and 8.8.4.11.3 binds it tighter than AND / OR: "The order of precedence of
      *> logical operators is 'NOT', 'AND', 'EXCLUSIVE-OR' or 'XOR', 'OR'".
      *> The grammar used to hoist ONE optional NOT over every object, so a condition-2's leading NOT negated the
      *> WHOLE condition: L5, L7 and L9 selected the wrong arm. The other legs pin the five-alternative NOT.
      *>   cite.py --check 14.9.13.4 "selection-subject [NOT] = selection-object" -> OK 4) a) 6.
      *>   cite.py --check 8.8.4.11.3 "The order of precedence of logical operators is 'NOT', 'AND'" -> OK
      *> EXPECTED VALUES (X = 3, A = 1, B = 2; X-THREE is X's level-88 for 3), from the spec, never from a run:
      *>   L1 WHEN NOT 3          GR4 a) 6. X NOT = 3            false -> L1 OTHER
      *>   L2 WHEN NOT A          GR4 a) 6. X NOT = A (3 vs 1)   true  -> L2 NOT-A
      *>   L3 WHEN NOT A + B      GR4 a) 6. X NOT = 3            false -> L3 OTHER
      *>   L4 WHEN NOT 1 THRU 2   GR4 a) 5. X < 1 OR X > 2       true  -> L4 NOT-RANGE
      *>   L5 TRUE / WHEN NOT A > B AND A > B   (NOT 1>2) AND 1>2 = true AND false = false
      *>                                                         -> L5 OTHER   (the hoist gave L5 MATCH)
      *>   L6 TRUE / WHEN NOT A > B             NOT 1>2 = true   -> L6 MATCH
      *>   L7 FALSE / WHEN NOT A > B OR A < B   (NOT 1>2) OR 1<2 = true; a FALSE subject matches only a false
      *>      condition (GR4 a) 3.)                              -> L7 OTHER   (the hoist gave L7 MATCH)
      *>   L8 TRUE / WHEN NOT X-THREE           NOT true = false -> L8 OTHER
      *>   L9 X ALSO TRUE / WHEN NOT 4 ALSO NOT A < B AND A > B
      *>      X NOT = 4 is true; (NOT 1<2) AND 1>2 = false AND false = false
      *>                                                         -> L9 OTHER   (the hoist gave L9 MATCH)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2722NO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
          88 X-THREE VALUE 3.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE X
              WHEN NOT 3 DISPLAY "L1 NOT-3"
              WHEN OTHER DISPLAY "L1 OTHER"
           END-EVALUATE
           EVALUATE X
              WHEN NOT A DISPLAY "L2 NOT-A"
              WHEN OTHER DISPLAY "L2 OTHER"
           END-EVALUATE
           EVALUATE X
              WHEN NOT A + B DISPLAY "L3 NOT-SUM"
              WHEN OTHER DISPLAY "L3 OTHER"
           END-EVALUATE
           EVALUATE X
              WHEN NOT 1 THRU 2 DISPLAY "L4 NOT-RANGE"
              WHEN OTHER DISPLAY "L4 OTHER"
           END-EVALUATE
           EVALUATE TRUE
              WHEN NOT A > B AND A > B DISPLAY "L5 MATCH"
              WHEN OTHER DISPLAY "L5 OTHER"
           END-EVALUATE
           EVALUATE TRUE
              WHEN NOT A > B DISPLAY "L6 MATCH"
              WHEN OTHER DISPLAY "L6 OTHER"
           END-EVALUATE
           EVALUATE FALSE
              WHEN NOT A > B OR A < B DISPLAY "L7 MATCH"
              WHEN OTHER DISPLAY "L7 OTHER"
           END-EVALUATE
           EVALUATE TRUE
              WHEN NOT X-THREE DISPLAY "L8 MATCH"
              WHEN OTHER DISPLAY "L8 OTHER"
           END-EVALUATE
           EVALUATE X ALSO TRUE
              WHEN NOT 4 ALSO NOT A < B AND A > B DISPLAY "L9 MATCH"
              WHEN OTHER DISPLAY "L9 OTHER"
           END-EVALUATE
           EXIT PROGRAM.
       END PROGRAM PB2722NO.
      *>--- test
      *> id: pb396_required_imperative_85
      *> rules: [GR-14.9.13.4-5, FMT-14.9.13.2, 1985-GR-VI.6.13.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB396 - THE POSITIVE CONTROL for the required imperative-statement operand, at the edition
      *> that INTRODUCED every one of these formats (COBOL-85). The rule is edition-independent, so this is the
      *> witness edition; the must-REJECT twins are tests/conformance/negative/pb396-*.cob.
      *>
      *> WHY IT EXISTS: `statementBlock*` in the control-flow grammar restored the zero case that ISO
      *> 5.2.6.2/5.2.6.3 forbid, and every one of the phrase positions below used to accept an EMPTY body in
      *> silence. Tightening the quantifier is only half a fix — this program is the other half: each position
      *> written WITH its imperative must still compile and must still produce the value the general rules give
      *> it, or the tightening would have been "satisfied" by refusing the construct.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.9.19.4 GR1 - condition-1 true => control to the first statement of statement-1, ELSE ignored
      *>                 => IF-THEN.
      *> 14.9.19.4 GR2 - condition-1 false => the THEN phrase is ignored and control goes to statement-2
      *>                 => IF-ELSE-2.
      *> 14.9.13.4 GR4 d) + GR5 a) - the WHEN phrases are analysed left to right and the selected phrase's
      *>                 imperative-statement-1 runs; consecutive WHEN phrases share the ONE imperative that
      *>                 follows them, so WHEN 7 / WHEN 1 both select it => EVAL-SHARED.
      *> 14.9.13.4 GR5 b) - no WHEN phrase selected and a WHEN OTHER phrase specified => imperative-statement-2
      *>                 => EVAL-OTHER.
      *> 14.9.13.4 GR5 c) - the statement is terminated "when no WHEN phrase is selected and no WHEN OTHER
      *>                 phrase is specified", so the third EVALUATE runs nothing and control reaches the next
      *>                 statement => EVAL-FALLTHROUGH, with EVAL-NO-MATCH-TAKEN absent. GR5 c)'s first clause
      *>                 is the same witness read the other way: EVAL-SHARED prints once and EVAL-NOT-TAKEN
      *>                 never, because the statement ends at the end of the selected arm.
      *> 14.9.28.4 GR9/GR10 - a Format-2 inline PERFORM with UNTIL and no TEST phrase tests the condition
      *>                 BEFORE each execution of imperative-statement-1, so N is augmented until N >= 3 and
      *>                 the loop ends with N = 3 => PERFORM-N=3.
      *> 14.9.37.4 GR5 - the serial SEARCH evaluates condition-1 at successive index values; R (2) = 7 is the
      *>                 first true, the index is left at that occurrence, and the WHEN's imperative runs
      *>                 (here a TWO-statement imperative, since 14.9.37.2's brace admits imperative-statement-2
      *>                 and 14.9.19.3 SR1's "one or more imperative statements" is the shape of every such
      *>                 operand) => SEARCH-N=2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB396REQIMP85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X    PIC 9 VALUE 1.
       01 N    PIC 9 VALUE 0.
       01 T.
          05 R PIC 9 OCCURS 3 TIMES INDEXED BY I.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X = 1
               DISPLAY "IF-THEN"
           ELSE
               DISPLAY "IF-ELSE"
           END-IF
           IF X = 9
               DISPLAY "IF-THEN-2"
           ELSE
               DISPLAY "IF-ELSE-2"
           END-IF
           EVALUATE X
               WHEN 7
               WHEN 1
                   DISPLAY "EVAL-SHARED"
               WHEN OTHER
                   DISPLAY "EVAL-NOT-TAKEN"
           END-EVALUATE
           EVALUATE X
               WHEN 7
                   DISPLAY "EVAL-SEVEN"
               WHEN OTHER
                   DISPLAY "EVAL-OTHER"
           END-EVALUATE
           EVALUATE X
               WHEN 7
                   DISPLAY "EVAL-NO-MATCH-TAKEN"
           END-EVALUATE
           DISPLAY "EVAL-FALLTHROUGH"
           PERFORM UNTIL N >= 3
               ADD 1 TO N
           END-PERFORM
           MOVE N TO N-E
           DISPLAY "PERFORM-N=" N-E
           MOVE 0 TO R (1)
           MOVE 7 TO R (2)
           MOVE 0 TO R (3)
           SET I TO 1
           SEARCH R
               AT END DISPLAY "SEARCH-NOTFOUND"
               WHEN R (I) = 7
                   SET N TO I
                   MOVE N TO N-E
                   DISPLAY "SEARCH-N=" N-E
           END-SEARCH
           EXIT PROGRAM.
       END PROGRAM PB396REQIMP85.
      *>--- test
      *> id: l1_evaluate_thru_through_equivalent
      *> rules: [SR-14.9.13.3-1]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.13.3 SR1 — "The words THROUGH and THRU are
      *> equivalent."  Every EVALUATE below is written TWICE, differing
      *> only in that one spelling of the range-expression word, so any
      *> difference between the two columns of a line is a violation.
      *> Range determination is NOT §2023:14.9.13.4's own: GR2 routes it to
      *> §2023:14.7.8, THROUGH phrase.  §2023:14.7.8 GR1 fixes the NUMERIC range —
      *> both endpoints and all algebraic values between — so 2 THRU 4
      *> hits N=2,3,4 only, and THAT is a spec obligation.  §2023:14.7.8 GR2
      *> does not fix the alphanumeric one: with no IN alphabet-name
      *> phrase "the collating sequence is defined by the implementor".
      *> So "B" THRU "D" with W-A="C" is IMPLEMENTOR-DEFINED; this
      *> implementation collates the native UTF-16 repertoire, in which
      *> B < C < D, so it answers HIT — this implementation's
      *> documented latitude, not a spec obligation.  What SR1 mandates
      *> about that line is only that the THRU and THROUGH columns
      *> AGREE.
      *> The NOT line rests on §2023:14.9.13.4 GR4a.5 instead, whose NOT
      *> form is the explicit conditional  subject < left-part OR
      *> subject > right-part  (and its operands are numeric anyway).
      *> Selection / WHEN OTHER per §2023:14.9.13.4 GR4 b)-d), GR5 a)-b).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1EVT01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 0.
       01 W-T PIC XXX VALUE SPACES.
       01 W-G PIC XXX VALUE SPACES.
       01 W-A PIC X VALUE SPACE.
       01  W-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      *> 2 THRU 4 against 2 THROUGH 4, over every value 1..6.
           PERFORM VARYING W-N FROM 1 BY 1 UNTIL W-N > 6
               EVALUATE W-N
                   WHEN 2 THRU 4
                       MOVE "HIT" TO W-T
                   WHEN OTHER
                       MOVE "MIS" TO W-T
               END-EVALUATE
               EVALUATE W-N
                   WHEN 2 THROUGH 4
                       MOVE "HIT" TO W-G
                   WHEN OTHER
                       MOVE "MIS" TO W-G
               END-EVALUATE
               MOVE W-N TO W-N-E
               DISPLAY "N=" W-N-E " THRU=" W-T " THROUGH=" W-G
           END-PERFORM.
      *> The NOT form of the same range, subject INSIDE the range.
           MOVE 3 TO W-N.
           EVALUATE W-N
               WHEN NOT 2 THRU 4
                   MOVE "HIT" TO W-T
               WHEN OTHER
                   MOVE "MIS" TO W-T
           END-EVALUATE.
           EVALUATE W-N
               WHEN NOT 2 THROUGH 4
                   MOVE "HIT" TO W-G
               WHEN OTHER
                   MOVE "MIS" TO W-G
           END-EVALUATE.
           DISPLAY "NOT3 THRU=" W-T " THROUGH=" W-G.
      *> An alphanumeric range: the equivalence is not numeric-only.
           MOVE "C" TO W-A.
           EVALUATE W-A
               WHEN "B" THRU "D"
                   MOVE "HIT" TO W-T
               WHEN OTHER
                   MOVE "MIS" TO W-T
           END-EVALUATE.
           EVALUATE W-A
               WHEN "B" THROUGH "D"
                   MOVE "HIT" TO W-G
               WHEN OTHER
                   MOVE "MIS" TO W-G
           END-EVALUATE.
           DISPLAY "ALPHA-C THRU=" W-T " THROUGH=" W-G.
           EXIT PROGRAM.
       END PROGRAM L1EVT01.
      *>--- test
      *> id: pb5481_literal_subject_literal_object_2002
      *> rules: [SR-14.9.13.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB5481. §2002:14.8.12.2 SR9 and §2023:14.9.13.3 SR10: "The
      *> permissible combinations of selection subject and selection object
      *> operands are indicated in Table 15", and the [NOT] literal row is blank
      *> under the literal subject column, so a literal subject against a literal
      *> object is refused (COBOL1634) from 2002. At --std 85 the pairing is
      *> legal (cases/VI.6.13@1985-EVALUATE-STATEMENT/
      *> pb5481_literal_subject_literal_object_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5481B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE 5
               WHEN 5 DISPLAY "SELECTED"
               WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
      *>--- test
      *> id: pb1682_evaluate_null_subject_is_identifier
      *> rules: [SR-14.9.13.3-10, SR-8.4.3.10.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1682 - the predefined NULL is an IDENTIFIER (ISO 1989:2023 8.4.3.1.2 identifier Format 8,
      *> predefined-address), so Table 15 of 14.9.13.3 SR10 ("The permissible combinations of selection subject
      *> and selection object operands are indicated in Table 15") reads an EVALUATE NULL subject in its Identifier
      *> column. The compiler read the presence of the grammar's nonNumericLiteral node as "a literal" and refused
      *> EVALUATE NULL WHEN P (identifier subject, identifier object) on the literal/identifier row. The pairing
      *> is a pointer relation (8.8.4.2.3, the 14.9.13.4 GR4 a) 6. "selection-subject [NOT] = selection-object").
      *>   cite.py --check 14.9.13.3 "The permissible combinations of selection subject and selection object" -> OK
      *> EXPECTED OUTPUT, from the spec, never from a run (P is a pointer item; NULL is guaranteed not to be any
      *> item's address, 8.4.3.10.4 GR2, and is equal to a pointer that holds it):
      *>   L1 P holds NULL      EVALUATE NULL WHEN P  : NULL = P is true        -> L1 EQ
      *>   L3 P holds NULL      EVALUATE P WHEN NULL  : P = NULL is true        -> L3 EQ
      *>   L2 P holds X's addr  EVALUATE NULL WHEN P  : NULL = P is false       -> L2 OTHER
      *>   L4 P holds X's addr  EVALUATE P WHEN NULL  : P = NULL is false       -> L4 OTHER
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1682NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO NULL
           EVALUATE NULL
              WHEN P DISPLAY "L1 EQ"
              WHEN OTHER DISPLAY "L1 OTHER"
           END-EVALUATE
           EVALUATE P
              WHEN NULL DISPLAY "L3 EQ"
              WHEN OTHER DISPLAY "L3 OTHER"
           END-EVALUATE
           SET P TO ADDRESS OF X
           EVALUATE NULL
              WHEN P DISPLAY "L2 EQ"
              WHEN OTHER DISPLAY "L2 OTHER"
           END-EVALUATE
           EVALUATE P
              WHEN NULL DISPLAY "L4 EQ"
              WHEN OTHER DISPLAY "L4 OTHER"
           END-EVALUATE
           GOBACK.
       END PROGRAM PB1682NS.
