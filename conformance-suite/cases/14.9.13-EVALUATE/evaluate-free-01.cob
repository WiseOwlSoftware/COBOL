*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2722-evaluate-not-any
*> rules: [FMT-14.9.13.2]
*> portable: unverified
*>---
      *> kb/Work PB2722. ISO 1989:2023 14.9.13.2 prints the bracketed NOT on five selection-object alternatives
      *> only - the figure note: "The bracketed `NOT` applies only to the first five alternatives, exactly as
      *> stacked" (identifier-2, literal-2, arithmetic-expression-2, boolean-expression-2, range-expression) - so
      *> NOT ANY is source no format admits, and 4.2.2 owes it a compile-time indication ("to indicate violations
      *> of the general formats"): COBOL3710, at every edition. Before the fix it compiled clean and bound to the
      *> negation of 14.9.13.4 GR4 a) 1.'s constant true ("If the selection object is the word ANY, the result is
      *> true"), so the arm could never run.
      *>   cite.py --check 14.9.13.2 "where selection-object is" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2722NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE X
              WHEN NOT ANY DISPLAY "NOT-ANY"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb2722-evaluate-not-false
*> rules: [FMT-14.9.13.2]
*> portable: unverified
*>---
      *> kb/Work PB2722. The FALSE twin of pb2722-evaluate-not-true. ISO 1989:2023 14.9.13.2 prints the bracketed
      *> NOT on five selection-object alternatives only - the figure note: "The bracketed `NOT` applies only to the
      *> first five alternatives, exactly as stacked" - and prints FALSE as a selection object of its own, with no
      *> NOT; the object here faces a CONDITION subject (Table 15 admits TRUE or FALSE there), so only the NOT is
      *> wrong: COBOL3710 at every edition, where the source used to compile clean.
      *>   cite.py --check 14.9.13.2 "where selection-object is" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2722NF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE X > 2
              WHEN NOT FALSE DISPLAY "NOT-FALSE"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb2722-evaluate-not-true
*> rules: [FMT-14.9.13.2]
*> portable: unverified
*>---
      *> kb/Work PB2722. ISO 1989:2023 14.9.13.2 prints the bracketed NOT on five selection-object alternatives
      *> only - the figure note: "The bracketed `NOT` applies only to the first five alternatives, exactly as
      *> stacked" (identifier-2, literal-2, arithmetic-expression-2, boolean-expression-2, range-expression) - and
      *> prints TRUE as a selection object of its own, with no NOT. The word TRUE is not a condition, so NOT TRUE is
      *> no condition-2 either: source no format admits, owed a compile-time indication by 4.2.2 ("to indicate
      *> violations of the general formats"): COBOL3710, at every edition. Before the fix it compiled clean.
      *>   cite.py --check 14.9.13.2 "where selection-object is" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2722NT.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE TRUE
              WHEN NOT TRUE DISPLAY "NOT-TRUE"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb396-evaluate-when-other-repeated
*> rules: [FMT-14.9.13.2]
*> portable: unverified
*>---
*> kb/Work PB396. ISO 14.9.13.2's general format (MEASURED off the PDF, page 648, printed folio 618) is
*>     EVALUATE selection-subject [ ALSO selection-subject ] ...
*>     { { WHEN selection-object [ ALSO selection-object ] ... } ... imperative-statement-1 } ...
*>     [ WHEN OTHER imperative-statement-2 ]
*>     [ END-EVALUATE ]
*> `[ WHEN OTHER imperative-statement-2 ]` is ONE bracketed phrase that FOLLOWS the repetition: ISO 5.2.7 scopes
*> an ellipsis to "the portion of the format between the determined pair of delimiters" - the brace group
*> immediately to its left - so the OTHER phrase is outside it and is admitted at most once, and last.
*> 14.9.13.4 GR5 b) is written for exactly one such phrase ("If no WHEN phrase is selected and a WHEN OTHER
*> phrase is specified, execution continues with imperative-statement-2") and says nothing about two.
*> The rule is edition-INDEPENDENT. Until PB396 WHEN OTHER was a second ALTERNATIVE of the repeated clause, so
*> it was admissible any number of times at any position and EvaluateBinder's `other = body` overwrote the
*> earlier one: SECOND-OTHER below silently replaced FIRST-OTHER, whose DISPLAY was never emitted and never
*> reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB396EVALWHENOTHERREPEATED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE X
               WHEN 3
                   DISPLAY "THREE"
               WHEN OTHER
                   DISPLAY "FIRST-OTHER"
               WHEN OTHER
                   DISPLAY "SECOND-OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb4382-evaluate-when-group-without-statement
*> rules: [FMT-14.9.13.2]
*> portable: unverified
*>---
*> kb/Work PB4382, PB4300. ISO 14.9.13.2 prints
*>     { { WHEN selection-object [ ALSO selection-object ] ... } ... imperative-statement-1 } ...
*>     [ WHEN OTHER imperative-statement-2 ]
*>   cite.py: OK  14.9.13.2  (General format) - "imperative-statement-2"
*> imperative-statement-1 stands inside the outer braces with no bracket, so each WHEN group requires it (ISO
*> 5.2.6.2 licenses an omission only for a bracketed portion; cite.py OK 5.2.6.2). WHEN 1 below has none, and the
*> WHEN OTHER phrase after it is written once, after the WHEN group: in its place. The refusal is COBOL2072 (the
*> group's statement is missing). It fails if the report at OTHER names a misplaced or repeated WHEN OTHER phrase
*> (COBOL2073), which the program does not hold.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4382WHENGROUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
01 W-A PIC X VALUE "A".
PROCEDURE DIVISION.
MAIN-P.
    EVALUATE W-N
        WHEN 1
        WHEN OTHER
            DISPLAY W-A
    END-EVALUATE
    STOP RUN.
*>--- test
*> id: pb4426-literal-after-a-completed-selection-object
*> rules: [FMT-14.9.13.2]
*> portable: unverified
*>---
*> kb/Work PB4426. ISO 14.9.13.2 prints each WHEN phrase as WHEN selection-object [ ALSO selection-object ] ... with
*> the group's imperative-statement-1 after it
*>   cite.py: OK  14.9.13.2  (General format) - "imperative-statement-2"
*> so after the completed selection object 1 below, the position takes what lengthens it (THRU, an operator, ALSO,
*> another WHEN) as well as a statement; a statement begins with the first word of its statement name (14.5.3.1,
*> cite.py OK), and the literal 5 is none. The parser has left the selection object by then, so its own set holds the
*> statements and not THRU: the refusal states only what is true wherever the statement arm fires (a statement may
*> begin there, and the token cannot begin one) and lists no expected word. It fails if the sentence lists an expected
*> set, which would claim that THRU or an operator is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4426SELOBJ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    EVALUATE W-N
        WHEN 1 5
            CONTINUE
    END-EVALUATE
    STOP RUN.
*>--- test
*> id: pb983-range-trailing-word-not-alphabet
*> rules: [FMT-14.9.13.2]
*> portable: unverified
*>---
      *> ISO 14.9.13.2: IN is an optional word in the range-expression's `[ IN alphabet-name-1 ]` (not
      *> underlined; 5.2.3), so a bare word after a THROUGH range's right-hand operand is in the
      *> alphabet-name-1 position. NO-SUCH-ALPHA declares no alphabet (12.3.7), so 14.9.13.3 SR3's
      *> alphabet-name-1 names nothing and 14.7.8 GR2's "collating sequence defined by that alphabet" has
      *> nothing to resolve to - refused, never read as the native order (kb/Work PB983).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB983NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-C
               WHEN "A" THRU "M" NO-SUCH-ALPHA DISPLAY "IN"
               WHEN OTHER                      DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb4300-evaluate-only-when-other-after-incomplete-display
*> rules: [FMT-14.9.13.2, FMT-14.9.11.2]
*> portable: unverified
*>---
*> kb/Work PB4300. ISO 14.9.11.2 prints DISPLAY's operand in braces, not brackets, so one is required
*>   cite.py: OK  14.9.11.2  (General format) - "mnemonic-name-1 ] [ WITH"
*> and the DISPLAY before WHEN OTHER below has none: that is the fault, at the WHEN. The WHEN OTHER phrase is the
*> program's only one, written after the WHEN group, which ISO 14.9.13.2 prints it after
*>   cite.py: OK  14.9.13.2  (General format) - "imperative-statement-2"
*> so the refusal is COBOL5506 at the WHEN (PB4301: a reserved word where an operand is due; the DISPLAY's operand is
*> what the position takes), which names no misplaced phrase. It fails if the report is COBOL2073
*> "A WHEN OTHER phrase may be specified at most once, and only after every WHEN phrase", which is false of the
*> program, or the bare COBOL0001 that names no operand.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4300ONLYOTHER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    EVALUATE TRUE
        WHEN W-N = 2 DISPLAY
        WHEN OTHER DISPLAY "O"
    END-EVALUATE
    STOP RUN.
*>--- test
*> id: pb912_evaluate_condition_subject_once
*> rules: [GR-14.9.13.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB912 + PB842 - A CONDITION SELECTION SUBJECT IS ASSIGNED ITS TRUTH VALUE ONCE, and a
      *> user-defined function inside it is activated once per execution of the EVALUATE statement - never
      *> refused, never once per WHEN. Every expected line is derived from the rule text, never from a run.
      *>
      *> ISO 14.9.13.4 GR3 - "At the beginning of the execution of the EVALUATE statement, each selection subject
      *>   is evaluated and assigned a value, a range of values, or a truth value"; GR3 e) - "Any selection
      *>   subject specified by condition-1 is assigned a truth value according to the rules for evaluating
      *>   conditional expressions".
      *> ISO 8.8.4.3.2 - a simple boolean condition is "[ NOT ] boolean-expression-1", so NOT BW is condition-1;
      *>   8.8.4.3.4 GR2 - "The condition NOT boolean-expression-1 evaluates to the reverse truth-value of
      *>   boolean-expression-1".
      *> ISO 13.5.4 GR1 - "Data items in the working-storage section of a program that does not have the initial
      *>   attribute, a function, a factory, or an object are static data", and 14.6.2.3.2 1) places static data
      *>   in the initial state only "The first time the function, method, or program in which it is described is
      *>   activated in a run unit" - so W45CNT's counter counts its own activations across the run unit.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *> NOTBW=T   BW is boolean 0, so NOT BW is true; the TRUE arm (the second) matches.
      *> U1=T      W45CNT(1) returns its activation count, 1 on the first activation, so the subject
      *>           W45CNT(1) = 1 is TRUE and stays TRUE for every WHEN: the FALSE arm fails, the TRUE arm matches.
      *>           (A per-WHEN re-evaluation would have compared 2 = 1 at the second arm and printed U1=NONE.)
      *> P=EQ2     ISO 14.9.13.3 SR8 - a partial-expression object "is treated as though it were specified as
      *>           condition-2, where condition-2 is the conditional expression that results from preceding
      *>           partial-expression-1 by the selection subject" - the subject GR3 already evaluated once. The
      *>           second activation returns 2: > 5 is false, = 3 is false, = 2 is true. (Re-evaluating the
      *>           subject inside each rewritten condition would compare 3, 4, 5 and print P=OTHER.)
      *> CALLS=003 the two EVALUATEs activated W45CNT exactly once each; the DISPLAY's own reference is the third.
      *> PCLS=NOT  W-NUM's content is "12A": the partial class test NUMERIC reads the subject's CHARACTER CONTENT
      *>           (8.8.4.4), which is not numeric, so the NOT NUMERIC arm matches.
      *> PSIGN=NEG W-S = -2: POSITIVE is false, NEGATIVE is true.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W45CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-CALLS PIC 9(3) VALUE 0.
       LINKAGE SECTION.
       01 A-IN PIC 9.
       01 R-OUT PIC 9(3).
       PROCEDURE DIVISION USING A-IN RETURNING R-OUT.
           ADD 1 TO W-CALLS
           MOVE W-CALLS TO R-OUT
           GOBACK.
       END FUNCTION W45CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB912CSUBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION W45CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BW PIC 1 VALUE B"0".
       01 W-AN PIC X(3) VALUE "12A".
       01 W-NUM REDEFINES W-AN PIC 9(3).
       01 W-S PIC S9 VALUE -2.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE NOT BW
               WHEN FALSE DISPLAY "NOTBW=F"
               WHEN TRUE DISPLAY "NOTBW=T"
           END-EVALUATE.
           EVALUATE FUNCTION W45CNT(1) = 1
               WHEN FALSE DISPLAY "U1=F"
               WHEN TRUE DISPLAY "U1=T"
               WHEN OTHER DISPLAY "U1=NONE"
           END-EVALUATE.
           EVALUATE FUNCTION W45CNT(1)
               WHEN > 5 DISPLAY "P=GT5"
               WHEN = 3 DISPLAY "P=EQ3"
               WHEN = 2 DISPLAY "P=EQ2"
               WHEN OTHER DISPLAY "P=OTHER"
           END-EVALUATE.
           DISPLAY "CALLS=" FUNCTION W45CNT(0).
           EVALUATE W-NUM
               WHEN NUMERIC DISPLAY "PCLS=NUM"
               WHEN NOT NUMERIC DISPLAY "PCLS=NOT"
           END-EVALUATE.
           EVALUATE W-S
               WHEN POSITIVE DISPLAY "PSIGN=POS"
               WHEN NEGATIVE DISPLAY "PSIGN=NEG"
           END-EVALUATE.
           GOBACK.
       END PROGRAM PB912CSUBJ.

*>--- test
*> id: pb6232_evaluate_later_subject_evaluated_first
*> rules: [GR-14.9.13.4-3, GR-14.9.13.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB6232 - EVERY SELECTION SUBJECT IS EVALUATED AT THE BEGINNING OF THE EVALUATE STATEMENT.
      *>
      *> §2023:14.9.13.4 GR3: "At the beginning of the execution of the EVALUATE statement, each selection
      *> subject is evaluated and assigned a value, a range of values, or a truth value." GR4 c): the pairs of a
      *> WHEN phrase are tested left to right and "no more pairs in that WHEN phrase are evaluated" after a false
      *> one, so a subject that is read only by a later pair of the first phrase is NOT evaluated by the test.
      *> §2023:8.4.2.3.4 GR2: a subscript past the highest occurrence sets EC-BOUND-SUBSCRIPT.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES (X = 2, J = 9, R has 3 occurrences):
      *>   1  EVALUATE X ALSO R (J), WHEN 1 ALSO 5: the first pair is false, yet R (J) is evaluated at the
      *>      beginning, so the declarative runs once and RESUME NEXT STATEMENT continues after END-EVALUATE:
      *>      "RAISED" then "1 CNT=01".
      *>   2  the same with WHEN ANY ALSO 5: the first pair is constant true, R (J) is evaluated: "2 CNT=02".
      *>   3  J = 2, R (2) = 5 and X = 1: no condition, WHEN 1 ALSO 5 is selected: "3 A CNT=02".
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6232EVL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 T.
          05 R PIC 9 OCCURS 3 VALUE 5.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D1P.
           ADD 1 TO CNT
           DISPLAY "RAISED".
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           EVALUATE X ALSO R (J)
              WHEN 1 ALSO 5 DISPLAY "A"
              WHEN OTHER DISPLAY "O"
           END-EVALUATE
           DISPLAY "1 CNT=" CNT
           EVALUATE X ALSO R (J)
              WHEN ANY ALSO 5 DISPLAY "A"
              WHEN OTHER DISPLAY "O"
           END-EVALUATE
           DISPLAY "2 CNT=" CNT
           MOVE 2 TO J
           MOVE 1 TO X
           EVALUATE X ALSO R (J)
              WHEN 1 ALSO 5 DISPLAY "3 A" WITH NO ADVANCING
              WHEN OTHER DISPLAY "3 O" WITH NO ADVANCING
           END-EVALUATE
           DISPLAY " CNT=" CNT
           GOBACK.
END PROGRAM PB6232EVL.
*>--- test
*> id: pb394_sending_value_evaluated_once_2023
*> rules: [GR-14.9.13.4-3, GR-14.9.13.4-4, GR-14.9.25.4-1]
*> accept: [2023]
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
       PROGRAM-ID. PB394SEND23.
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
END PROGRAM PB394SEND23.
*>--- test
*> id: pb394_sending_value_evaluated_once_2002
*> rules: [GR-14.9.13.4-3, GR-14.9.25.4-1]
*> accept: [2002]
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
       PROGRAM-ID. PB394SEND02.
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
END PROGRAM PB394SEND02.
