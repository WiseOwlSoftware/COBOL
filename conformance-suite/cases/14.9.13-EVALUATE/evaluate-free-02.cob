*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb394_sending_value_evaluated_once_2014
*> rules: [GR-14.9.13.4-3, GR-14.9.25.4-1]
*> accept: [2014]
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
      *>                        with the NEW B and stores the TEMP, so C(5) = 5 => B=5, C5=00005.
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
      *> GR1-FN                 MOVE FUNCTION RANDOM TO F1, F2 - "the function-identifier is evaluated only
      *>                        once", so the two receivers hold the SAME value: SAME.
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
       PROGRAM-ID. PB394SEND14.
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
       PROCEDURE DIVISION.
           MOVE 1 TO A(1)
           MOVE 2 TO A(2)
           MOVE 5 TO A(3)
           MOVE 4 TO A(4)
           MOVE 9 TO A(5)
           MOVE 3 TO B
           MOVE A(B) TO B, C(B)
           DISPLAY "GR1-EX-B=" B
           DISPLAY "GR1-EX-C5=" C(5)

           MOVE 1 TO K
           MOVE 3 TO K, T(K)
           DISPLAY "GR1-RECV-K=" K
           DISPLAY "GR1-RECV-T3=" T(3)

           MOVE "ABCDEF" TO W-G
           MOVE W-G TO G2, W-R1
           DISPLAY "GR1-OVER-G=" W-G
           DISPLAY "GR1-OVER-R=" W-R1

           MOVE W-S(W-P:2) TO W-P, W-RM2
           DISPLAY "GR1-REFMOD-P=" W-P
           DISPLAY "GR1-REFMOD-R=" W-RM2

           MOVE FUNCTION RANDOM(1) TO F0
           MOVE FUNCTION RANDOM TO F1, F2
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
           DISPLAY "GR1-ODO-N=" N
           DISPLAY "GR1-ODO-J3=[" J3 "]"

           MOVE FUNCTION RANDOM(1) TO F0
           MOVE FUNCTION RANDOM TO E-SUBJ
           EVALUATE E-SUBJ
              WHEN 0 THRU 0.25
                 MOVE "BAND1" TO E-CTRL-BR
              WHEN 0.25 THRU 0.5
                 MOVE "BAND2" TO E-CTRL-BR
              WHEN OTHER
                 MOVE "BAND3" TO E-CTRL-BR
           END-EVALUATE
           MOVE FUNCTION RANDOM TO E-CTRL-NEXT

           MOVE FUNCTION RANDOM(1) TO F0
           EVALUATE FUNCTION RANDOM
              WHEN 0 THRU 0.25
                 MOVE "BAND1" TO E-TEST-BR
              WHEN 0.25 THRU 0.5
                 MOVE "BAND2" TO E-TEST-BR
              WHEN OTHER
                 MOVE "BAND3" TO E-TEST-BR
           END-EVALUATE
           MOVE FUNCTION RANDOM TO E-TEST-NEXT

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
           GOBACK.
END PROGRAM PB394SEND14.
*>--- test
*> id: pb3974_expression_subject_frozen_past_carrier
*> rules: [GR-14.9.13.4-3, GR-8.4.3.2.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3974 (review R1-1) - AN EXPRESSION FROZEN FOR ITS EVALUATION ORDER IS HELD EVEN WHEN
      *> ITS DIGIT BOUND PASSES THE 38-DIGIT SCALED CARRIER.  The bound of WS-B * WS-B * WS-B over
      *> PIC 9(15) is 45 digits, but its VALUE is what the item holds, and here it is 8.
      *> ISO 14.9.13.4 GR3: "At the beginning of the execution of the EVALUATE statement, each selection
      *> subject is evaluated and assigned a value" - c) for an arithmetic-expression: "a numeric value
      *> according to the rules for evaluating an arithmetic expression".  ISO 8.4.3.2.4 GR2: "its
      *> arguments are evaluated individually in the order specified in the list of arguments, from left
      *> to right", so an argument is read before a later argument's activation changes its operand.
      *> RVBMP adds 1 to the EXTERNAL WS-B and answers twice its formal (the same storage, 14.2.3 GR8),
      *> so with WS-B = 2:
      *>   CUBE3 - FUNCTION SUM (WS-B * WS-B * WS-B, FUNCTION RVBMP (WS-B)): the first argument is 8
      *>           when it is evaluated, RVBMP then answers 3 * 2 = 6, so the sum is 14 (not 27 + 6).
      *>   EVAL  - EVALUATE WS-B * WS-B * WS-B: the subject is 8 at the beginning, so the WHEN that calls
      *>           RVBMP (6, WS-B becomes 3) is false and WHEN 8 is selected (not WHEN 27).
      *>   CUBE2 - the same shape at 30 digits, inside the carrier: 4 + 6 = 10 (the control).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RVBMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC 9(15) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(15).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 1 TO WS-B.
           COMPUTE L-R = L-X * 2.
           GOBACK.
       END FUNCTION RVBMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3974FZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RVBMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC 9(15) EXTERNAL.
       01 WS-R PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO WS-B.
           COMPUTE WS-R =
               FUNCTION SUM(WS-B * WS-B, FUNCTION RVBMP(WS-B)).
           DISPLAY "CUBE2=" WS-R " B=" WS-B.
           MOVE 2 TO WS-B.
           COMPUTE WS-R =
               FUNCTION SUM(WS-B * WS-B * WS-B, FUNCTION RVBMP(WS-B)).
           DISPLAY "CUBE3=" WS-R " B=" WS-B.
           MOVE 2 TO WS-B.
           EVALUATE WS-B * WS-B * WS-B
              WHEN FUNCTION RVBMP(WS-B) DISPLAY "EVAL=BMP"
              WHEN 8 DISPLAY "EVAL=8"
              WHEN 27 DISPLAY "EVAL=27"
              WHEN OTHER DISPLAY "EVAL=OTHER"
           END-EVALUATE.
           GOBACK.
       END PROGRAM PB3974FZ.
*>--- test
*> id: pb6228_bare_condition_object_subscript_not_hoisted
*> rules: [GR-14.9.13.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB6228 - an EVALUATE selection object is evaluated only when its WHEN phrase is analyzed
      *> (14.9.13.4 GR4: the pairs of a WHEN phrase are analyzed left to right; cite.py --check "14.9.13.4 GR4" OK).
      *> X = 1 selects the FIRST WHEN, so the second WHEN's bare level-88 object T-OK, whose subscript holds
      *> FUNCTION RANDOM, is never analyzed and RANDOM must not run. The generator is seeded with 7, EVALUATE runs,
      *> RANDOM is drawn once (R1); it is re-seeded with 7 and drawn once (R2). Without a hidden draw in the EVALUATE
      *> the first draw after the seed is the same number both times, so the program prints UNTOUCHED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6228A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01 T-TAB.
          05 T-FLAG PIC X OCCURS 3 VALUE "Y".
             88 T-OK VALUE "Y".
       01 R1 PIC 9V9(6).
       01 R2 PIC 9V9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R1 = FUNCTION RANDOM (7).
           EVALUATE TRUE
              WHEN X = 1
                 DISPLAY "ONE"
              WHEN T-OK (FUNCTION INTEGER (FUNCTION RANDOM * 3) + 1)
                 DISPLAY "OK"
           END-EVALUATE.
           COMPUTE R1 = FUNCTION RANDOM.
           COMPUTE R2 = FUNCTION RANDOM (7).
           COMPUTE R2 = FUNCTION RANDOM.
           IF R1 = R2 DISPLAY "UNTOUCHED" ELSE DISPLAY "HOISTED".
           GOBACK.
END PROGRAM PB6228A.
*>--- test
*> id: pb6228_bare_condition_object_subscript_refused_85
*> rules: [GR-14.9.13.4-4]
*> portable: unverified
*>---
      *> kb/Work PB6228 - the program of pb6228_bare_condition_object_subscript_not_hoisted below COBOL 2002: its
      *> arithmetic-expression subscript is not a COBOL-85 subscript (ISO 1989:2002 Annex F.2 item 133), so it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6228B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01 T-TAB.
          05 T-FLAG PIC X OCCURS 3 VALUE "Y".
             88 T-OK VALUE "Y".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE TRUE
              WHEN X = 1
                 DISPLAY "ONE"
              WHEN T-OK (FUNCTION INTEGER (FUNCTION RANDOM * 3) + 1)
                 DISPLAY "OK"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb2722_evaluate_partial_not_ownership
*> rules: [GR-14.9.13.4-4, FMT-14.9.13.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2722 - the 2002 legs of conformance-suite/cases/14.9.13-EVALUATE/pb2722_evaluate_object_not_ownership: a NOT that
      *> begins partial-expression-1 is THAT expression's own, and NOT boolean-expression-2 is the bracketed NOT
      *> ISO 1989:2023 14.9.13.2 prints ("The bracketed `NOT` applies only to the first five alternatives, exactly as
      *> stacked"). 14.9.13.3 SR5: "A selection object is a partial-expression if the leftmost portion of the
      *> selection object is a relational operator, a class condition without the identifier, a sign condition
      *> without the identifier" - `NOT >` is a relational operator (8.7.5), `NOT NUMERIC` and `NOT POSITIVE` are
      *> the class / sign condition's own IS [NOT]. SR8 then reads the object as the condition that results from
      *> preceding it by the subject, and 8.8.4.12.4 GR1 fills in each abbreviated relation's subject.
      *> The grammar used to hoist ONE optional NOT over every object, so it negated the WHOLE partial expression:
      *> P1 and P5 selected the wrong arm.
      *>   cite.py --check 14.9.13.3 "A selection object is a partial-expression if the leftmost portion of the
      *>     selection object is a relational operator, a class condition without the identifier" -> OK 5)
      *> EXPECTED VALUES (X = 3, T = "ABC", N = -2; BA = 1100, BC = 1010, BX = 1000), from the spec:
      *>   P1 WHEN NOT > 5 AND < 2   X NOT > 5 AND X < 2 = true AND false   -> P1 OTHER (the hoist gave P1 MATCH)
      *>   P2 WHEN NOT > 5           X NOT > 5 = true                       -> P2 MATCH
      *>   P3 WHEN NOT NUMERIC       "ABC" IS NOT NUMERIC = true            -> P3 MATCH
      *>   P4 WHEN NOT POSITIVE      -2 IS NOT POSITIVE = true              -> P4 MATCH
      *>   P5 WHEN NOT < 5 OR = 3    X NOT < 5 OR X = 3 = false OR true     -> P5 MATCH (the hoist gave P5 OTHER)
      *>   B1 WHEN NOT BA B-AND BC   GR4 a) 6. BX NOT = 1000 = false        -> B1 OTHER
      *>   B2 WHEN NOT BA B-OR BC    GR4 a) 6. BX NOT = 1110 = true         -> B2 MATCH
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2722PN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
       01 T PIC X(3) VALUE "ABC".
       01 N PIC S9 VALUE -2.
       01 BA PIC 1(4) VALUE B"1100".
       01 BC PIC 1(4) VALUE B"1010".
       01 BX PIC 1(4) VALUE B"1000".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE X
              WHEN NOT > 5 AND < 2 DISPLAY "P1 MATCH"
              WHEN OTHER DISPLAY "P1 OTHER"
           END-EVALUATE
           EVALUATE X
              WHEN NOT > 5 DISPLAY "P2 MATCH"
              WHEN OTHER DISPLAY "P2 OTHER"
           END-EVALUATE
           EVALUATE T
              WHEN NOT NUMERIC DISPLAY "P3 MATCH"
              WHEN OTHER DISPLAY "P3 OTHER"
           END-EVALUATE
           EVALUATE N
              WHEN NOT POSITIVE DISPLAY "P4 MATCH"
              WHEN OTHER DISPLAY "P4 OTHER"
           END-EVALUATE
           EVALUATE X
              WHEN NOT < 5 OR = 3 DISPLAY "P5 MATCH"
              WHEN OTHER DISPLAY "P5 OTHER"
           END-EVALUATE
           EVALUATE BX
              WHEN NOT BA B-AND BC DISPLAY "B1 MATCH"
              WHEN OTHER DISPLAY "B1 OTHER"
           END-EVALUATE
           EVALUATE BX
              WHEN NOT BA B-OR BC DISPLAY "B2 MATCH"
              WHEN OTHER DISPLAY "B2 OTHER"
           END-EVALUATE
           GOBACK.
END PROGRAM PB2722PN.
*>--- test
*> id: pb4446-evaluate-refused-range-object-undefined-name
*> rules: [SR-14.9.13.3-10]
*> portable: unverified
*>---
*> kb/Work PB4446. ISO 14.9.13.3 SR10 and Table 15 leave a range-expression object blank against the TRUE selection
*> subject, so the pair is refused (COBOL1634). The range's own operands are not the pair's: 8.4.2.1, "In order to use a
*> resource, a statement shall contain a reference that uniquely identifies that resource", is broken by UNDEFX, which
*> no declaration gives, and 4.2.2 requires the warning mechanism "to indicate violations of the general formats and
*> the explicit syntax rules". Fails if the refusal hides the COBOL1639 about UNDEFX (the refusal used to return before
*> the range was bound), or if the program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4446R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           EVALUATE TRUE
               WHEN UNDEFX THRU 3
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb400-evaluate-signed-sole-literal-pair
*> rules: [SR-14.9.13.3-10, GR-14.9.13.4-1]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.4 GR1: "If an operand of the EVALUATE statement consists of a
      *> single literal, that operand is treated as a literal, not as an expression",
      *> and §2023:8.3.3.3.2 SR2 puts an ADJACENT sign inside the literal ("If a sign is
      *> used, it shall appear as the leftmost character of the literal").  So `-5` is a
      *> LITERAL selection subject, `6` is a literal selection object, and §2023:14.9.13.3
      *> SR10 Table 15 leaves the literal × literal cell BLANK — "a space indicates an
      *> invalid combination".
      *> The unsigned spelling of this program was already refused; the signed one was
      *> ACCEPTED, because the classifier routed the sole-literal question through the
      *> §2023:8.8.4.7.3 SR2 "single data item not enclosed in parentheses" descent, for
      *> which a leading sign makes the operand compound (kb/Work PB400).  Two rules,
      *> opposite answers, one helper.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB400NLIT.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE -5
               WHEN 6
                   DISPLAY "HIT"
               WHEN OTHER
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb4606-evaluate-refused-pair-bare-operand-undefined-name
*> rules: [SR-14.9.13.3-10, GR-8.8.4.12.4-1]
*> portable: unverified
*>---
*> kb/Work PB4606. ISO 14.9.13.3 SR10: "The permissible combinations of selection subject and selection object operands
*> are indicated in Table 15", and Table 15 marks the TRUE selection subject with a partial-expression object invalid,
*> so the pair is refused (COBOL1634). That is a fault of the PAIR. The partial-expression's succeeding bare operand is
*> a reference of its own: 8.8.4.12.4 GR1, "The effect of using abbreviations is as if the last preceding stated
*> subject were inserted in place of the omitted subject, and the last stated relational operator were inserted in
*> place of the omitted relational operator", makes UNDEFX in "> 1 AND UNDEFX" the object of the relation "> UNDEFX",
*> and 8.4.2.1, "In order to use a resource, a statement shall contain a reference that uniquely identifies that
*> resource", is broken by UNDEFX, which no declaration gives. 4.2.2 requires the warning mechanism "to indicate
*> violations of the general formats and the explicit syntax rules", so BOTH are indicated. Fails if the Table 15
*> refusal hides the COBOL1639 (the standalone walk of the refused object skipped a bare operand), or if the program
*> is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4606A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           EVALUATE TRUE
               WHEN > 1 AND UNDEFX
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb4627-evaluate-refused-pair-abbreviated-relation-after-class-condition
*> rules: [SR-14.9.13.3-10, GR-8.8.4.12.4-1]
*> portable: unverified
*>---
*> kb/Work PB4627. ISO 14.9.13.3 SR10 and Table 15 refuse the pair (TRUE selection subject, partial-expression object):
*> COBOL1634. The partial-expression "NUMERIC AND > 1" is also a fault of its own: 14.9.13.3 SR5 makes NUMERIC a class
*> condition without its identifier, a complete simple condition, and 8.8.4.12.4 GR1, "The insertion of an omitted
*> subject and/or relational operator terminates once a complete simple condition is encountered within a complex
*> condition", ends the insertion there, so "> 1" has no subject to insert (8.8.4.12.1: "any relation condition except the
*> first may be abbreviated", within a consecutive sequence of relation conditions). The same condition in an IF
*> draws COBOL2552 for the "> 1". 4.2.2 requires the warning mechanism "to indicate violations of the general formats
*> and the explicit syntax rules", so BOTH are indicated. Fails if the Table 15 refusal hides the COBOL2552 (the
*> standalone walk of the refused object bound every abbreviated relation as if an insertion were in flight), or if the
*> program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4627B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           EVALUATE TRUE
               WHEN NUMERIC AND > 1
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb4627-evaluate-refused-pair-value-after-condition-name
*> rules: [SR-14.9.13.3-10, GR-8.8.4.12.4-1]
*> portable: unverified
*>---
*> kb/Work PB4627. ISO 14.9.13.3 SR10 and Table 15 refuse the pair (TRUE selection subject, partial-expression object):
*> COBOL1634. That is a fault of the PAIR. The object's own condition is a second, independent one. 8.8.4.12.4 GR1,
*> "The insertion of an omitted subject and/or relational operator terminates once a complete simple condition is
*> encountered within a complex condition", ends the insertion at the level-88 condition-name C88 in "> 1 AND C88 AND 5",
*> so 5 is the object of no relation and, standing alone, is no condition either: 8.8.4.2.1, "The simple conditions are
*> the relation, boolean, class, condition-name, switch-status, sign, and omitted-argument conditions". The same
*> condition in an IF draws COBOL2318 for the 5. 4.2.2 requires the warning mechanism "to indicate violations of the
*> general formats and the explicit syntax rules", so BOTH are indicated. Fails if the Table 15 refusal hides the
*> COBOL2318 (the standalone walk of the refused object read every plain value as the inserted subject's object), or
*> if the program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4627A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
          88 C88 VALUE 3.
       PROCEDURE DIVISION.
           EVALUATE TRUE
               WHEN > 1 AND C88 AND 5
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb4446-evaluate-refused-pair-object-subscript
*> rules: [SR-14.9.13.3-10, SR-8.4.2.3.3-2]
*> portable: unverified
*>---
*> kb/Work PB4446. ISO 14.9.13.3 SR10: "The permissible combinations of selection subject and selection object operands
*> are indicated in Table 15", and Table 15 leaves an identifier object blank against the TRUE selection subject, so the
*> pair is refused (COBOL1634). That is a fault of the PAIR. The object's own reference is a separate one: 8.4.2.3.3 SR2,
*> "If a subscript is specified, the data description entry describing qualified-data-name-1 or the conditional variable
*> associated with qualified-condition-name-1 shall contain an OCCURS clause or shall be subordinate to a data
*> description entry that contains an OCCURS clause", refuses RELF (1) over the scalar 01 RELF, whatever it is paired
*> with (and 8.4.6.2.1 3) a) makes the contained program's own RELF the referenced item over its container's GLOBAL
*> level-88 of the spelling). 4.2.2 requires the warning mechanism "to indicate violations of the general formats and
*> the explicit syntax rules", so BOTH are indicated. Fails if the Table 15 refusal hides the COBOL2096 (the refusal
*> used to return before the object was bound), or if the program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4446A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 K PIC 9 VALUE 1.
             88 RELF VALUE 1.
       PROCEDURE DIVISION.
           CALL "PB4446B".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4446B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RELF PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           EVALUATE TRUE
               WHEN RELF (1)
                   DISPLAY "B"
           END-EVALUATE.
           EXIT PROGRAM.
       END PROGRAM PB4446B.
       END PROGRAM PB4446A.
*>--- test
*> id: pb4707-evaluate-refused-pair-address-after-boolean-relation
*> rules: [SR-14.9.13.3-10, SR-8.8.4.12.3-1]
*> portable: unverified
*>---
*> kb/Work PB4707, the address-identifier arm. 14.9.13.3 SR10 and Table 15 refuse the pair (TRUE selection subject,
*> partial-expression object): COBOL1634. The object's own condition "> 1 AND B1 = B2 AND ADDRESS OF A" is a second,
*> independent fault: "B1 = B2" involves operands of class boolean, so it is a boolean relation condition (8.8.4.2.1), and
*> 8.8.4.12.3 SR1, "Relation-condition-1 shall not be a boolean relation condition.", forbids the abbreviation that
*> would make ADDRESS OF A the object of an inserted subject and operator: COBOL2723, as the same condition in an IF
*> draws. Fails if the address-identifier arm of the standalone walk binds it as the object of the carried relation
*> without asking whether that relation is a boolean one (the walk drew COBOL1634 alone), or if the program is accepted.
*>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4707B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           EVALUATE TRUE
               WHEN > 1 AND B1 = B2 AND ADDRESS OF A
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
