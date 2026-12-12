*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-refused-evaluate-range
*> rules: [SR-14.9.13.3-4]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.13.3 SR4: "The two operands in a range-expression shall be of the same class and shall not be of
      *> class boolean, message-tag, object, or pointer." (cite.py --check 14.9.13.3 OK, SR 4.)
      *> Both ends of the range are message tags.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDEVALUATERANGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           EVALUATE T WHEN T THRU T DISPLAY "A" END-EVALUATE
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDEVALUATERANGE.
*>--- test
*> id: pb3355-evaluate-range-strong-group-and-alphanumeric
*> rules: [SR-14.9.13.3-4]
*> portable: unverified
*>---
      *> kb/Work PB3355 - ISO 14.9.13.3 SR4: "The two operands in a range-expression shall be of the same class"
      *> (cite.py --check 14.9.13.3 "The two operands in a range-expression shall be of the same class" -> OK). 8.5.2.1:
      *> "Both the class and the category of a strongly-typed group item are the type-name specified in the TYPE clause"
      *> (cite.py --check 8.5.2.1 -> OK), so the strongly-typed group V (class REC-T) and the alphanumeric item HI-X
      *> (class alphanumeric) are two classes, and the range V THRU HI-X is refused by SR4 itself (COBOL2107), not by
      *> the relation rule the range lowers to. The class lattice answers ALPHANUMERIC for a strong group because
      *> 15.3 item 2 says so for a function ARGUMENT, which is not a range operand.
      *> Why this can fail: the range-class screen compared the lattice's two answers (alphanumeric = alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355EVN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 F1 PIC X(2).
       01 V TYPE REC-T.
       01 HI-X PIC X(2).
       01 S PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "BB" TO S
           EVALUATE S
             WHEN V THRU HI-X DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb3355-evaluate-range-strong-groups-of-two-types
*> rules: [SR-14.9.13.3-4]
*> portable: unverified
*>---
      *> kb/Work PB3355 - ISO 14.9.13.3 SR4: "The two operands in a range-expression shall be of the same class"
      *> (cite.py --check 14.9.13.3 "The two operands in a range-expression shall be of the same class" -> OK). 8.5.2.1:
      *> "Both the class and the category of a strongly-typed group item are the type-name specified in the TYPE clause"
      *> (cite.py --check 8.5.2.1 -> OK), so LO (class TYPE-A) and HI (class TYPE-B) are two classes though both
      *> types hold one PIC X(2) leaf, and the range LO THRU HI is refused by SR4 itself (COBOL2107).
      *> Why this can fail: the range-class screen compared the lattice's two answers (alphanumeric = alphanumeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355EVN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TYPE-A IS TYPEDEF STRONG.
          05 F1 PIC X(2).
       01 TYPE-B IS TYPEDEF STRONG.
          05 F2 PIC X(2).
       01 LO TYPE TYPE-A.
       01 HI TYPE TYPE-B.
       01 S TYPE TYPE-A.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "BB" TO F1 OF S
           EVALUATE S
             WHEN LO THRU HI DISPLAY "IN"
             WHEN OTHER DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb3355_evaluate_range_same_type_strong_groups
*> rules: [SR-14.9.13.3-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3355 - ISO 14.9.13.3 SR4's LEGAL side for strongly-typed groups. The rule: "The two operands in a
      *> range-expression shall be of the same class and shall not be of class boolean, message-tag, object, or
      *> pointer" (cite.py --check 14.9.13.3 "The two operands in a range-expression shall be of the same class" -> OK).
      *> 8.5.2.1 makes the class of a strongly-typed group its type-name (cite.py --check 8.5.2.1 "Both the class and
      *> the category of a strongly-typed group item are the type-name specified in the TYPE clause" -> OK), so two
      *> groups of the SAME type are of the same class and the range is legal; the selection subject is a group of
      *> that type too (8.8.4.2.12 compares two strongly-typed groups of one type element by element).
      *> Why this can fail: the refusal pair pb3355-evaluate-range-strong-group-and-alphanumeric and
      *> pb3355-evaluate-range-strong-groups-of-two-types holds the other side of the boundary, so a screen that
      *> refused EVERY strongly-typed range end (a type-name never "the same class" as anything) would pass those two
      *> and fail here, where the ends are one type. A screen that took a strong group for plain alphanumeric would
      *> pass this program and fail the pair.
      *> Expected: AA <= BB <= CC is IN; ZZ is OUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355EVOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 F1 PIC X(2).
       01 LO TYPE REC-T.
       01 HI TYPE REC-T.
       01 V TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AA" TO F1 OF LO
           MOVE "CC" TO F1 OF HI
           MOVE "BB" TO F1 OF V
           EVALUATE V
             WHEN LO THRU HI DISPLAY "BB=IN"
             WHEN OTHER DISPLAY "BB=OUT"
           END-EVALUATE
           MOVE "ZZ" TO F1 OF V
           EVALUATE V
             WHEN LO THRU HI DISPLAY "ZZ=IN"
             WHEN OTHER DISPLAY "ZZ=OUT"
           END-EVALUATE
           GOBACK.
END PROGRAM PB3355EVOK.
*>--- test
*> id: pb399-evaluate-range-boolean-class
*> rules: [SR-14.9.13.3-4]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR4's first excluded class: "The two operands in a range-expression shall be of the
      *> same class and shall not be of class boolean, message-tag, object, or pointer."  A PIC 1 item is of
      *> class and category boolean (§2023:8.5.2.1 Table 2), and §2023:8.8.4.2.2 Format 2 admits boolean operands for
      *> EQUALITY only — a range has no boolean meaning to lower to.
      *>
      *> ⚠ The operand rule and the COMPARISON rule are two different rules and this case is the operand
      *> one.  The relation checkpoint's COBOL0844 ("boolean operands compare for equality only") is
      *> about a comparison that has already been admitted; SR4 says the range may not be WRITTEN, which is
      *> one phase earlier and does not depend on which of the two lowerings the range happens to take
      *> (an inverted or IN-alphabet range builds a membership node and reaches no relation at all).
      *> PIC 1 / USAGE BIT is a COBOL-2002 introduction.
      *>
      *> ⚠ THE SELECTION SUBJECT IS AN IDENTIFIER, NOT A BOOLEAN ONE, ON PURPOSE.  Table 15's
      *> `[NOT] range-expression` row is blank under the Boolean-expression COLUMN, so a boolean SUBJECT
      *> against a range object is independently invalid under SR10 and would draw COBOL1634 as well —
      *> the case would then reject for a rule that is not the one under test
      *> (feedback_green_gates_arent_evidence).  Identifier x range-expression is 'Y', so the only rule
      *> left to catch this program is SR4's exclusion of the range OPERANDS' class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399RBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X  PIC X(2) VALUE "01".
       01 WS-LO PIC 1(2) VALUE B"00".
       01 WS-HI PIC 1(2) VALUE B"11".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-X
               WHEN WS-LO THRU WS-HI
                   DISPLAY "BOOL-MATCHED"
               WHEN OTHER
                   DISPLAY "BOOL-OTHER"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb399-evaluate-range-pointer-class
*> rules: [SR-14.9.13.3-4]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR4 names FOUR classes a range-expression's operands may not be of: "The two
      *> operands in a range-expression shall be of the same class and shall not be of class boolean,
      *> message-tag, object, or pointer."  This range's ends are USAGE POINTER items, class pointer by
      *> §2023:8.5.2.1 Table 2.
      *>
      *> The exclusion has teeth of its own: a range lowers to `selection-subject >= left-part AND
      *> selection-subject <= right-part` (§2023:14.9.13.4 GR4a.5) and §2023:8.8.4.2.2 Format 3 prints no ordering
      *> operator at all for a message-tag/object/pointer relation, so the lowering has no comparison to
      *> mean.  Before this screen the compiler emitted it anyway and ORDERED RAW ADDRESSES (kb/Work PB399).
      *> USAGE POINTER is a COBOL-2002 introduction, so the case is written from 2002 up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399RPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE POINTER.
       01 WS-Q USAGE POINTER.
       01 WS-R USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-P
               WHEN WS-Q THRU WS-R
                   DISPLAY "PTR-MATCHED"
               WHEN OTHER
                   DISPLAY "PTR-OTHER"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb843-bare-classname-numeric-subject
*> rules: [SR-14.9.13.3-5]
*> portable: unverified
*>---
      *> kb/Work PB843. A BARE class-name selection object is 14.9.13.3 SR5's "class condition without the
      *> identifier", and SR8 splices the selection subject in as that identifier - so the class condition's
      *> own operand rules apply to the SUBJECT. 8.8.4.4.3 SR4: "ALPHABETIC, ALPHABETIC-LOWER,
      *> ALPHABETIC-UPPER, or class-name-1 shall not be specified if the category of the data item referenced
      *> by identifier-1 is boolean, numeric, or numeric-edited." WS-N is numeric. Before PB843 the bare word
      *> bound as identifier-2 and drew "'MY-DIG' is not defined" - the right verdict for the wrong reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB843NEG1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS MY-DIG IS "0" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-N
               WHEN MY-DIG DISPLAY "DIG"
               WHEN OTHER  DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb398_evaluate_partial_expression
*> rules: [SR-14.9.13.3-5, SR-14.9.13.3-6, SR-14.9.13.3-8, SR-14.9.13.3-10, GR-14.9.13.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.9.13.3 SR5 / SR7 d) / SR8 / SR6 e) + 14.9.13.4 GR4 a) 2. - partial-expression-1, the selection
      *> object whose LEFTMOST portion is elided. SR5: "A selection object is a partial-expression if the
      *> leftmost portion of the selection object is a relational operator, a class condition without the
      *> identifier, a sign condition without the identifier, or a sign condition without the arithmetic
      *> expression." SR8 gives it its meaning - the object "is treated as though it were specified as
      *> condition-2, where condition-2 is the conditional expression that results from preceding
      *> partial-expression-1 by the selection subject" - and GR4 a) 2. evaluates that expression and makes its
      *> truth value the result of the pair's analysis. kb/Work PB398: NONE of these four shapes parsed, so five
      *> rules had no code site and Table 15's Partial-expression row was a lookup no operand could reach.
      *>
      *> EXPECTED VALUES, each computed from the rewrite SR8 prescribes (never from a run):
      *>   A  WS-N=7, object `> 5`      -> `WS-N > 5`                    -> true   -> GT5
      *>   B  object `> 5 AND < 10`     -> `WS-N > 5 AND < 10`, which SR7 d) licenses ("a sequence of COBOL
      *>      words such that, were it preceded by the corresponding selection subject, a conditional expression
      *>      would result") and 8.8.4.12.4 GR1 reads as an abbreviated combined relation: 7>5 AND 7<10
      *>                                                                 -> true   -> BETWEEN
      *>   C  WS-X="123" PIC X(3), object `NUMERIC` -> `WS-X IS NUMERIC`, and 8.8.4.4.4 GR3 makes an operand of
      *>      only digits NUMERIC                                        -> true   -> NUM
      *>   D  WS-Y="AB1", object `IS NOT NUMERIC` -> `WS-Y IS NOT NUMERIC`
      *>                                                                 -> true   -> NOTNUM
      *>   E  WS-Z=-4, object `NEGATIVE` (SR5's "sign condition without the identifier") -> `WS-Z IS NEGATIVE`,
      *>      8.8.4.7.4 GR1: the value is less than zero                 -> true   -> NEG
      *>   F  object `NOT > 5` - the group's leading NOT (14.9.13.2's object figure brackets NOT over the first
      *>      five alternatives only, so `NOT >` is equally the relational operator of 8.8.4.12; both readings
      *>      give NOT(WS-N > 5), which is 7 NOT > 5)                     -> false  -> LE5-NO
      *>   G  `> 5 ALSO "123"` against `WS-N ALSO WS-X` - SR7 pairs by ordinal position, GR4 b) requires every
      *>      pair true                                                   -> true   -> PAIR
      *>   H  object `< 0 OR > 100` -> `WS-N < 0 OR > 100`                -> false  -> INRANGE
      *>   I  SR6 e) - "if the selection object is a partial expression and the selection subject is a data item
      *>      of the class boolean or numeric, the selection subject is treated as an identifier": WS-N is class
      *>      numeric, object `= 7` -> `WS-N = 7`                         -> true   -> EQ7
      *>   J  Table 15's Partial-expression row is 'Y' under the LITERAL column too: `EVALUATE 7 WHEN > 5`
      *>                                                                  -> true   -> LIT-GT5
      *>   K  and under the ARITHMETIC-EXPRESSION column: `EVALUATE WS-N + 1 WHEN > 7` -> 8 > 7
      *>                                                                  -> true   -> EXPR-GT7
      *>   L  SR6 e)'s OTHER antecedent - a BOOLEAN data item subject. BW is PIC 1 USAGE BIT holding B"1", which
      *>      SR6 d) would call boolean-expression-1; e) names the narrower case (the object is a partial
      *>      expression) and makes it identifier-1. Table 15's Partial-expression row is 'Y' under BOTH columns,
      *>      so the reclassification changes no verdict - what it fixes is WHAT THE SUBJECT IS in the spliced
      *>      condition, an identifier reference rather than an expression evaluation. The pair is what this line
      *>      pins: `BW = B"1"` over B"1"                                   -> true   -> BOOL-EQ1
      *>   M  and its negation, `NOT = B"1"` (the group's NOT over the same partial) -> false -> BOOL-EQ1
      *>   N  SR5's class shape reaching a SPECIAL-NAMES user class rather than a reserved class-name: `IS
      *>      MY-DIGIT` over CLASS MY-DIGIT IS "0" THRU "9", which 8.8.4.4.4 GR3 e) makes true when the operand
      *>      consists entirely of the class's characters - WS-X is "123"      -> true   -> CLASS-YES
      *>      (The IS is what makes this spelling unambiguous: a BARE class-name is indistinguishable from
      *>      identifier-2 in the grammar and still binds as identifier-2 - reported as its own mechanism.)
      *>
      *> EDITION: filed at 2002 because the traceability inventory records these rows 2002+, an edition edge
      *> INFERRED from the feature history and not from any edition text this repo holds (specs/ISO_COBOL_2023.md
      *> carries only 2023, whose Annex E records no EVALUATE change). No introduction gate is fired, so the
      *> construct also parses at 85: gating on an unproven edge would REJECT LEGAL SOURCE if the inference is
      *> wrong, while not gating under-rejects at worst. Overturnable in one line (kb/Work PB398).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398PE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS MY-DIGIT IS "0" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) VALUE 7.
       01 WS-X PIC X(3) VALUE "123".
       01 WS-Y PIC X(3) VALUE "AB1".
       01 WS-Z PIC S9(3) VALUE -4.
       01 BW   PIC 1 USAGE BIT VALUE B"1".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-N
               WHEN > 5          DISPLAY "A=GT5"
               WHEN OTHER        DISPLAY "A=LE5"
           END-EVALUATE
           EVALUATE WS-N
               WHEN > 5 AND < 10 DISPLAY "B=BETWEEN"
               WHEN OTHER        DISPLAY "B=OUTSIDE"
           END-EVALUATE
           EVALUATE WS-X
               WHEN NUMERIC      DISPLAY "C=NUM"
               WHEN OTHER        DISPLAY "C=NOTNUM"
           END-EVALUATE
           EVALUATE WS-Y
               WHEN IS NOT NUMERIC DISPLAY "D=NOTNUM"
               WHEN OTHER          DISPLAY "D=NUM"
           END-EVALUATE
           EVALUATE WS-Z
               WHEN NEGATIVE     DISPLAY "E=NEG"
               WHEN OTHER        DISPLAY "E=NOTNEG"
           END-EVALUATE
           EVALUATE WS-N
               WHEN NOT > 5      DISPLAY "F=LE5"
               WHEN OTHER        DISPLAY "F=LE5-NO"
           END-EVALUATE
           EVALUATE WS-N ALSO WS-X
               WHEN > 5 ALSO "123" DISPLAY "G=PAIR"
               WHEN OTHER          DISPLAY "G=NOPAIR"
           END-EVALUATE
           EVALUATE WS-N
               WHEN < 0 OR > 100 DISPLAY "H=OUTRANGE"
               WHEN OTHER        DISPLAY "H=INRANGE"
           END-EVALUATE
           EVALUATE WS-N
               WHEN = 7          DISPLAY "I=EQ7"
               WHEN OTHER        DISPLAY "I=NE7"
           END-EVALUATE
           EVALUATE 7
               WHEN > 5          DISPLAY "J=LIT-GT5"
               WHEN OTHER        DISPLAY "J=LIT-LE5"
           END-EVALUATE
           EVALUATE WS-N + 1
               WHEN > 7          DISPLAY "K=EXPR-GT7"
               WHEN OTHER        DISPLAY "K=EXPR-LE7"
           END-EVALUATE
           EVALUATE BW
               WHEN = B"1"       DISPLAY "L=BOOL-EQ1"
               WHEN OTHER        DISPLAY "L=BOOL-NE1"
           END-EVALUATE
           EVALUATE BW
               WHEN NOT = B"1"   DISPLAY "M=BOOL-NE1"
               WHEN OTHER        DISPLAY "M=BOOL-EQ1"
           END-EVALUATE
           EVALUATE WS-X
               WHEN IS MY-DIGIT  DISPLAY "N=CLASS-YES"
               WHEN OTHER        DISPLAY "N=CLASS-NO"
           END-EVALUATE
           GOBACK.
END PROGRAM PB398PE.
*>--- test
*> id: pb400_evaluate_boolean_sr6_pair
*> rules: [SR-14.9.13.3-6, GR-14.9.13.4-3, GR-14.9.13.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR6 is a MIRRORED PAIR, and this exercises both arms plus the
      *> two identity arms beside them:
      *>   a) "If the selection subject is TRUE or FALSE and the selection object is a
      *>      boolean expression that results in one boolean character, the selection
      *>      object is treated as a boolean condition and therefore condition-2."
      *>   b) "If the selection object is TRUE or FALSE and the selection subject is a
      *>      boolean expression that results in one boolean character, the selection
      *>      subject is treated as a boolean condition and therefore condition-1."
      *>   c)/d) against a counterpart that is NOT TRUE or FALSE the boolean operand
      *>      stays boolean-expression-2 / boolean-expression-1, and Table 15 marks
      *>      boolean-expression × boolean-expression permissible; §2023:14.9.13.4 GR4a 6.
      *>      then lowers the pair to `selection-subject = selection-object`.
      *> Arm b) did not exist: the subject stayed a value, the TRUE object bound as a
      *> standalone condition, and the emitted program died at run time on conforming
      *> source (kb/Work PB400).  §2023:8.8.2 makes "an identifier referencing a boolean data
      *> item" and "a boolean literal" boolean expressions, and its rules 9/10 give each
      *> its result length — the length SR6 turns on.
      *> §2023:8.8.4.3.4 GR1 fixes the truth value: "Boolean-expression-1 evaluates true if
      *> the result of the expression is 1 and evaluates false if the result is 0."
      *> ⛔ THE OPERATOR SHAPE OF boolean-expression-2, added 2026-09-22 with kb/Work PB394's landing:
      *> the two SR6 a) legs above use the DEGENERATE forms (a bare identifier, a bare literal), and the
      *> traceability row for §2023:14.9.13.4 GR4 recorded exactly that as a reservation - boolean OPERATORS in
      *> a condition context had been staged grammar residue, so no witness reached the alternative the
      *> printed selection-object figure names boolean-expression-2.  They do reach it now, and these two
      *> legs are what says so.  §2023:8.7.2 lists B-AND ("AND operation (boolean conjunction)") and B-OR among
      *> the boolean operators, §2023:8.8.2 SR6 its formation table, and §2023:8.8.4.3.4 GR1 the truth value
      *> of the one-character result:
      *>   OPOR   W-B1 B-OR W-B0  = B"1" -> one boolean character -> SR6 a) condition-2 -> true  -> Y
      *>   OPAND  W-B1 B-AND W-B0 = B"0" -> one boolean character -> SR6 a) condition-2 -> false -> N
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB400BOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-B1 PIC 1 USAGE BIT VALUE B"1".
       01 W-B0 PIC 1 USAGE BIT VALUE B"0".
       01 W-B2 PIC 1(2) USAGE BIT VALUE B"01".
       PROCEDURE DIVISION.
       MAIN-P.
      *> SR6 b) — a one-boolean-character SUBJECT against TRUE/FALSE objects.
           EVALUATE W-B1
               WHEN TRUE
                   DISPLAY "SR6B-1=T"
               WHEN FALSE
                   DISPLAY "SR6B-1=F"
           END-EVALUATE.
           EVALUATE W-B0
               WHEN TRUE
                   DISPLAY "SR6B-0=T"
               WHEN FALSE
                   DISPLAY "SR6B-0=F"
           END-EVALUATE.
      *> SR6 a) — the SAME items in the transposed cell.
           EVALUATE TRUE
               WHEN W-B1
                   DISPLAY "SR6A-1=T"
               WHEN OTHER
                   DISPLAY "SR6A-1=F"
           END-EVALUATE.
           EVALUATE TRUE
               WHEN W-B0
                   DISPLAY "SR6A-0=T"
               WHEN OTHER
                   DISPLAY "SR6A-0=F"
           END-EVALUATE.
      *> A boolean LITERAL is a boolean expression too (§2023:8.8.2), and its own length is
      *> one boolean character, so SR6 applies to it in both positions as well.
           EVALUATE B"1"
               WHEN TRUE
                   DISPLAY "LIT-1=T"
               WHEN FALSE
                   DISPLAY "LIT-1=F"
           END-EVALUATE.
           EVALUATE B"0"
               WHEN TRUE
                   DISPLAY "LIT-0=T"
               WHEN FALSE
                   DISPLAY "LIT-0=F"
           END-EVALUATE.
      *> SR6 c)/d) — neither side TRUE or FALSE, so BOTH stay boolean expressions and
      *> GR4 a) 6. compares them for equality.  A TWO-position operand is legal here
      *> (Table 15 boolean-expression × boolean-expression = 'Y'); it is only against
      *> TRUE or FALSE that SR6's one-character test excludes it.
           EVALUATE W-B2
               WHEN B"01"
                   DISPLAY "B2-EQ=Y"
               WHEN OTHER
                   DISPLAY "B2-EQ=N"
           END-EVALUATE.
           EVALUATE W-B2
               WHEN B"10"
                   DISPLAY "B2-NE=N"
               WHEN OTHER
                   DISPLAY "B2-NE=Y"
           END-EVALUATE.
           EVALUATE W-B1
               WHEN W-B0
                   DISPLAY "B1B0=EQ"
               WHEN OTHER
                   DISPLAY "B1B0=NE"
           END-EVALUATE.
      *> SR6 a) over a boolean expression built with an OPERATOR - the alternative the
      *> figure calls boolean-expression-2, beyond its degenerate identifier/literal forms.
           EVALUATE TRUE
               WHEN W-B1 B-OR W-B0
                   DISPLAY "OPOR=Y"
               WHEN OTHER
                   DISPLAY "OPOR=N"
           END-EVALUATE.
           EVALUATE TRUE
               WHEN W-B1 B-AND W-B0
                   DISPLAY "OPAND=Y"
               WHEN OTHER
                   DISPLAY "OPAND=N"
           END-EVALUATE.
           GOBACK.
END PROGRAM PB400BOOL.
*>--- test
*> id: pb400-evaluate-boolean-width-vs-truefalse
*> rules: [SR-14.9.13.3-6, SR-14.9.13.3-10]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR6 a)/b) reclassify a boolean operand to a boolean CONDITION
      *> only when it "results in one boolean character".  W-B2 is PICTURE 1(2), so its
      *> result is TWO boolean characters (§2023:8.8.2 GR10 — "a boolean value whose
      *> length shall be the number of boolean positions of the larger item referenced")
      *> and it stays boolean-expression-1.  §2023:14.9.13.3 SR10 Table 15 leaves the
      *> boolean-expression × TRUE-or-FALSE cell BLANK, so this is a syntax-rule
      *> violation and therefore a compile-time diagnostic.
      *> It used to compile and die at run time with "boolean-literal condition"; the
      *> length test SR6 turns on was implemented nowhere (kb/Work PB400).  The
      *> ONE-character spelling of the same program is legal and is pinned by
      *> conformance-suite/cases/14.9.13-EVALUATE/pb400_evaluate_boolean_sr6_pair.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB400NBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-B2 PIC 1(2) USAGE BIT VALUE B"01".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE W-B2
               WHEN TRUE
                   DISPLAY "HIT"
               WHEN FALSE
                   DISPLAY "MISS"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: message-tag-evaluate-null
*> rules: [SR-14.9.13.3-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 14.9.13.3 SR7 a): "Identifiers, literals, or expressions appearing within a selection
      *> object shall be valid operands for comparison to the corresponding operand in the set of selection subjects in
      *> accordance with 8.8.4.2, Simple relation conditions." (cite.py --check 14.9.13.3 OK, SR 7 a).) A message tag is a
      *> selection subject and NULL a valid operand for comparison to it (8.8.4.2.3 SR5 with 8.4.3.10.3 SR1: cite.py --check
      *> OK), so WHEN NULL selects on the tag's NULL content. T holds NULL, so the first WHEN is chosen.
      *> Derived: N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTEVALN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE T
              WHEN NULL DISPLAY "N"
              WHEN OTHER DISPLAY "O"
           END-EVALUATE
           GOBACK.
       END PROGRAM MTEVALN.
*>--- test
*> id: message-tag-refused-evaluate-figurative
*> rules: [SR-14.9.13.3-7]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-4 and R1-5 - 14.9.13.3 SR7 a): "Identifiers, literals, or expressions appearing within a
      *> selection object shall be valid operands for comparison to the corresponding operand in the set of selection
      *> subjects in accordance with 8.8.4.2, Simple relation conditions." (cite.py --check 14.9.13.3 OK, SR 7 a).) A
      *> figurative constant is no valid operand against a message tag (8.8.4.2.3 SR5, 8.4.3.10.3 SR1: cite.py --check OK),
      *> so EVALUATE T WHEN SPACE is the relation `T = SPACE` the Format 3 screen refuses (COBOL0869).
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTEVALF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE T
              WHEN SPACE DISPLAY "A"
           END-EVALUATE
           STOP RUN.
       END PROGRAM MTEVALF.
