*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5123-not-is-simple-operator-2014
*> rules: [FMT-8.8.4.12.2]
*> portable: unverified
*>---
      *> kb/Work PB5123, review R1-1. NOT before an IS-led simple relational operator in an abbreviated tail. The
      *> 2014 and 2023 general formats (§2014:8.8.4.2.4.1; §2023:8.8.4.12.2) admit NOT there only alone before
      *> object-1, and IS > is a simple relational operator, so NOT IS > C is in no format: COBOL0902, construct
      *> abbreviated-not-is-simple-operator-removed-2014. At 85 it is the logical NOT (§1985:VI.6.3.3 GRL2.2) and at
      *> 2002 the NOT is part of the operator (§2002:8.8.4.2.4.3 GR2b); the 2002 reading runs in
      *> cases/8.8.4.2.4@2002-ABBREVIATED-COMBINED-RELATION-CONDITIONS/pb5123_not_is_simple_operator_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5123N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 9.
       01 C PIC 9 VALUE 6.
       PROCEDURE DIVISION.
       MAIN.
           IF A > B AND NOT IS > C
               DISPLAY "X"
           ELSE
               DISPLAY "Y"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1390-abbreviated-relation-without-subject
*> rules: [SR-8.8.4.12.1-1, GR-8.8.4.12.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1390 — the TERMINATION half of ISO §2023:8.8.4.12.4 GR1: "The insertion of an omitted subject and/or
      *> relational operator terminates once a complete simple condition is encountered within a complex
      *> condition." After the class condition B IS NUMERIC nothing is carried, so `OR < 2` has no subject to
      *> insert (§2023:8.8.4.12.1 lets a relation omit its subject only when a preceding relation condition supplies
      *> one). It was refused with no diagnostic (the COBOL2319 internal-error net); it is now COBOL2552.
      *> (A group that OPENS with an abbreviated relation, `OR (< 2)`, never parses: every leading tier begins
      *> with an unabbreviated condition.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W68NAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           IF A = 1 OR B IS NUMERIC OR < 2
               DISPLAY "T"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1391-abbrev-after-boolean-expression-relation
*> rules: [SR-8.8.4.12.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1391, the boolean-OPERATOR parse path of the same rule. `B1 B-AND B2 = B"0"` is a relation of
      *> boolean expressions (8.8.4.2.2 Format 2), a boolean relation condition, so 8.8.4.12.3 SR1 forbids
      *> abbreviating after it. This arm already refused `OR = B3`, but through the COBOL2319 internal-error
      *> net with a wrong reason ("no subject precedes it": the relation IS a relation, and a boolean one); it
      *> now names the rule (COBOL2723).
      *>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1391NEG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       01 B3 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
       MAIN.
           IF B1 B-AND B2 = B"0" OR = B3
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1391-abbrev-equal-after-boolean-literal-relation
*> rules: [SR-8.8.4.12.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1391. ISO 1989:2023 8.8.4.12.3 SR1 with the boolean-LITERAL relation: `B1 = B"0"` involves an
      *> operand of class boolean (8.8.4.2.1), so `OR = B3` may not abbreviate after it, whichever operand carries
      *> the class. The omitted-subject-and-operator form (`OR B3`) is the bare-object arm of the same carry.
      *>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1391NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"0".
       01 B3 PIC 1 VALUE B"1".
       01 N  PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           IF B1 = B"0" OR = B3
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF
           IF B1 = B"0" AND N
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1391-abbrev-not-equal-after-boolean-relation
*> rules: [SR-8.8.4.12.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1391. ISO 1989:2023 8.8.4.12.3 SR1 - "Relation-condition-1 shall not be a boolean relation
      *> condition." 8.8.4.2.1 - "A relation condition involving operands of class boolean is a boolean relation
      *> condition". `B1 = B2` compares two boolean items, so it is a boolean relation and `OR <> B3` may not
      *> abbreviate after it. The comparison arm that binds it seeded the abbreviation carry like any relation, so
      *> the program compiled and printed T, expanded as B1 <> B3 - a silent wrong reading of source the standard
      *> does not define. The prohibition is now a property of the relation's operand class, decided where the carry
      *> is seeded (COBOL2723).
      *>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
      *>   cite.py --check 8.8.4.2.1 "A relation condition involving operands of class boolean is a boolean
      *>     relation condition" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1391NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"0".
       01 B2 PIC 1 VALUE B"1".
       01 B3 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN.
           IF B1 = B2 OR <> B3
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1391-evaluate-partial-after-boolean-relation
*> rules: [SR-8.8.4.12.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1391, the EVALUATE seeding site of the same carry. 14.9.13.3 SR8 treats the partial-expression
      *> `= B2 OR <> B3` as the conditional expression that results from preceding it by the selection subject B1,
      *> i.e. `B1 = B2 OR B1 <> B3` with the second relation abbreviated. B1 = B2 is a boolean relation
      *> (8.8.4.2.1), so 8.8.4.12.3 SR1 forbids the abbreviation exactly as in an IF.
      *>   cite.py --check 14.9.13.3 "If a selection object is specified by partial-expression-1, that selection
      *>     object is treated as though it were specified as condition-2" -> OK 8)
      *>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1391NEG4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"0".
       01 B2 PIC 1 VALUE B"1".
       01 B3 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE B1
               WHEN = B2 OR <> B3 DISPLAY "T"
               WHEN OTHER DISPLAY "F"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb1391_boolean_relations_stated_in_full
*> rules: [SR-8.8.4.12.3-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1391, the positive side. ISO 1989:2023 8.8.4.12.3 SR1 forbids abbreviating AFTER a boolean
      *> relation; it does not make a boolean relation illegal, and a boolean item written as the next simple
      *> condition is a SIMPLE BOOLEAN CONDITION (8.8.4.3.4 GR1: true if the result of the expression is 1), not an
      *> abbreviated object. B1 = 0, B2 = 1, B3 = 1, each one boolean position (8.8.4.3.3 SR1).
      *>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
      *>   cite.py --check 8.8.4.3.4 "Boolean-expression-1 evaluates true if the result of the expression is 1"
      *>     -> OK 1)
      *>   B1 = B2 OR B1 <> B3   both relations stated in full: false OR true               -> T1
      *>   B1 = B2 AND B3        false AND (B3 is true)                                      -> F2
      *>   B1 = B1 AND B2        true AND (B2 as a condition = true); the abbreviation
      *>                         reading B1 = B2 would be false                              -> T3
      *>   B1 = B1 AND B1        true AND (B1 as a condition = false); the abbreviation
      *>                         reading B1 = B1 would be true                               -> F4
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1391POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"0".
       01 B2 PIC 1 VALUE B"1".
       01 B3 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN.
           IF B1 = B2 OR B1 <> B3 DISPLAY "T1" ELSE DISPLAY "F1".
           IF B1 = B2 AND B3 DISPLAY "T2" ELSE DISPLAY "F2".
           IF B1 = B1 AND B2 DISPLAY "T3" ELSE DISPLAY "F3".
           IF B1 = B1 AND B1 DISPLAY "T4" ELSE DISPLAY "F4".
           GOBACK.
END PROGRAM PB1391POS.
*>--- test
*> id: pb4707-abbrev-after-boolean-relation-object-fault
*> rules: [SR-8.8.4.12.3-1]
*> portable: unverified
*>---
*> kb/Work PB4707. `B1 = B2` involves operands of class boolean, a boolean relation condition (8.8.4.2.1), so 8.8.4.12.3
*> SR1, "Relation-condition-1 shall not be a boolean relation condition.", refuses the abbreviation `OR UNDEFX`:
*> COBOL2723. UNDEFX is a second, independent fault of the same condition: no declaration gives the name, so the reference
*> identifies no resource (8.4.2.1, COBOL1639), and 4.2.2 requires the warning mechanism "to indicate violations of the
*> general formats and the explicit syntax rules". The refusal used to return before it bound the abbreviation's
*> object, so COBOL1639 stayed hidden behind it. Fails if COBOL1639 is not indicated, or if the program is accepted.
*>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4707E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
       MAIN.
           IF B1 = B2 OR UNDEFX
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF
           STOP RUN.
*>--- test
*> id: pb4707-address-after-boolean-expression-relation
*> rules: [SR-8.8.4.12.3-1]
*> portable: unverified
*>---
*> kb/Work PB4707, the address-identifier sibling of pb1391-abbrev-after-boolean-expression-relation. `B1 B-AND B2 =
*> B"0"` is a relation of boolean expressions (8.8.4.2.2 Format 2), a boolean relation condition, so 8.8.4.12.3 SR1,
*> "Relation-condition-1 shall not be a boolean relation condition.", forbids abbreviating after it. The bare
*> ADDRESS OF A omits the subject and the operator, which is the abbreviation SR1 refuses: COBOL2723, as the bare 5 of
*> the pb1391 case draws. The address arm used to ask "is a subject carried?" only, and a boolean-expression relation
*> carries none, so it reported COBOL2318 ("used as a condition"), a different rule. Fails if the address is called
*> no condition rather than a refused abbreviation, or if the program is accepted.
*>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4707D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       01 A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           IF B1 B-AND B2 = B"0" AND ADDRESS OF A
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF
           STOP RUN.
*>--- test
*> id: pb4762-evaluate-partial-boolean-object-figurative-subject
*> rules: [SR-8.8.4.12.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4762, the EVALUATE leading-shape seeding site of the SR1 carry (PB1391). 14.9.13.3 SR8 treats the
      *> partial-expression "= B2 AND <> B3" as the condition that results from preceding it by the selection subject, i.e.
      *> "ZERO = B2 AND <> B3". Figurative ZERO is boolean by context (8.3.3.6.4 GR4), so "ZERO = B2" involves operands of
      *> class boolean: a boolean relation (8.8.4.2.1), and 8.8.4.12.3 SR1 forbids abbreviating after it, exactly as in the
      *> IF "IF ZERO = B2 AND <> B3", which draws COBOL2723. The carry was seeded from the subject alone, and a figurative
      *> subject is not of class boolean, so only the OBJECT B2 says the relation is boolean: the program compiled.
      *>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4762A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B2 PIC 1 VALUE B"0".
       01 B3 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE ZERO
               WHEN = B2 AND <> B3 DISPLAY "T"
               WHEN OTHER DISPLAY "F"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: l1-abbrev-relation-insertion-not-not
*> rules: [SR-8.8.4.12.3-2]
*> portable: unverified
*>---
      *> ISO §2023:8.8.4.12.3 SR2 — the RESULT OF IMPLIED INSERTION in an
      *> abbreviated combined relation condition shall comply with
      *> Table 5; an abbreviation whose expansion yields 'NOT NOT' is
      *> refused.
      *>   cite.py --check 8.8.4.12.3 "The result of implied insertion
      *>     shall comply with the rules of Table 5, Combinations of
      *>     conditions, logical operators, and parentheses." -> OK 2)
      *>   cite.py --check 8.8.4.12.4 "The effect of using abbreviations
      *>     is as if the last preceding stated subject were inserted in
      *>     place of the omitted subject, and the last stated relational
      *>     operator were inserted in place of the omitted relational
      *>     operator." -> OK 1)
      *>   cite.py --check 8.8.4.11.3 "the pair 'NOT NOT' is not
      *>     permissible" -> OK (Table 5 NOTE)
      *> DERIVATION. In 'A = B AND NOT NOT C' the operand C has neither
      *> subject nor relational operator, so it is the abbreviated form
      *> whose subject (A) and operator (=) are inserted (GR1); the
      *> nearer NOT is the abbreviation's own NOT (the 8.8.4.12.2 format
      *> admits NOT before object-1) and the farther NOT can only be the
      *> logical operator of the enclosing complex condition. The result
      *> of insertion is 'A = B AND NOT NOT A = C'. Table 5's NOT row
      *> admits only "simple-condition, (" after a NOT, and its NOTE
      *> names 'NOT NOT' as not permissible, so SR2 is violated and the
      *> source must be rejected at every edition (a syntax error, the
      *> generic parse diagnostic, COBOL5506 at the C that no relational
      *> operator follows: kb/Work PB5784 reads the first NOT as logical).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1ABNN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 1.
       01 C PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = B AND NOT NOT C
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF.
           STOP RUN.
