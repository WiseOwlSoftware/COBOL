*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4707-evaluate-refused-pair-value-after-boolean-expression-relation
*> rules: [SR-14.9.13.3-10, SR-8.8.4.12.3-1]
*> portable: unverified
*>---
*> kb/Work PB4707. ISO 14.9.13.3 SR10 and Table 15 refuse the pair (TRUE selection subject, partial-expression object):
*> COBOL1634. That is a fault of the PAIR; the object's own condition is a second, independent one. In
*> "> 1 AND B1 B-AND B2 = B"0" AND 5" the relation "B1 B-AND B2 = B"0"" involves operands of class boolean, so it is a
*> boolean relation condition (8.8.4.2.1), and 8.8.4.12.3 SR1, "Relation-condition-1 shall not be a boolean relation
*> condition.", forbids abbreviating after it: the 5 omits its subject and operator, so COBOL2723, as the same condition in
*> an IF draws (pb1391-abbrev-after-boolean-expression-relation). 4.2.2 requires the warning mechanism "to indicate
*> violations of the general formats and the explicit syntax rules", so BOTH are indicated. Fails if the standalone walk
*> of the refused object asks whether an insertion is in flight before it asks whether the relation is a boolean one
*> (a boolean-expression relation carries no subject, so the 5 was called "no condition", COBOL2318, a different rule),
*> or if the program is accepted.
*>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4707A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           EVALUATE TRUE
               WHEN > 1 AND B1 B-AND B2 = B"0" AND 5
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb4762-evaluate-refused-pair-boolean-object-then-abbreviation
*> rules: [SR-14.9.13.3-10, SR-8.8.4.12.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4762, the standalone walk's LEADING arm of a refused EVALUATE object. 14.9.13.3 SR10 and Table 15 refuse the
      *> pair (TRUE selection subject, partial-expression object): COBOL1634. The object "= B2 AND <> B3" is a second,
      *> independent fault: "= B2" involves an operand of class boolean, a boolean relation (8.8.4.2.1), and 8.8.4.12.3 SR1,
      *> "Relation-condition-1 shall not be a boolean relation condition.", forbids the abbreviation "<> B3": COBOL2723, as
      *> the same condition draws in an IF. Fails if the leading arm of the walk never asks whether its relation is a boolean
      *> one (the walk drew COBOL1634 alone).
      *>   cite.py --check 8.8.4.12.3 "Relation-condition-1 shall not be a boolean relation condition." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4762B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B2 PIC 1 VALUE B"0".
       01 B3 PIC 1 VALUE B"1".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE TRUE
               WHEN = B2 AND <> B3 DISPLAY "T"
               WHEN OTHER DISPLAY "F"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb4707-evaluate-refused-pair-simple-boolean-condition-length
*> rules: [SR-14.9.13.3-10, SR-8.8.4.3.3-1]
*> portable: unverified
*>---
*> kb/Work PB4707. ISO 14.9.13.3 SR10 and Table 15 refuse the pair (TRUE selection subject, partial-expression object):
*> COBOL1634. The object's own condition "> 1 AND BW" is a second, independent fault: BW, a bare boolean item, is a
*> simple boolean condition (8.8.4.3), and 8.8.4.3.3 SR1, "Boolean-expression-1 shall reference only boolean items of
*> length 1.", refuses it because BW is a boolean item of length 2: COBOL1511, as the same condition in an IF draws
*> (l1-bool-condition-length-8). Fails if the standalone walk of the refused object ends the insertion at the boolean
*> operand without asking the length-1 screen that only the simple-boolean-condition wrapper carries (the walk drew
*> COBOL1634 alone), or if the program is accepted.
*>   cite.py --check 8.8.4.3.3 "Boolean-expression-1 shall reference only boolean items of length 1." -> OK 1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4707C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BW PIC 1(2) VALUE B"10".
       PROCEDURE DIVISION.
           EVALUATE TRUE
               WHEN > 1 AND BW
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb399-evaluate-fewer-objects-than-subjects
*> rules: [SR-14.9.13.3-2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR2: "The number of selection objects within each set of selection objects shall be
      *> equal to the number of selection subjects."  TWO selection subjects, ONE selection object.
      *>
      *> THE OTHER DIRECTION, AND THE ONE WITH NO DIAGNOSTIC AT ANY STAGE (kb/Work PB399).  The pairing loop
      *> ran to the number of objects WRITTEN, so the surplus subjects were never paired with anything and
      *> the WHEN phrase matched on the strict subset of pairs that happened to appear: illegal source
      *> silently branching on part of its own selection set.  SR2 is an EQUALITY, so both directions are
      *> violations; an index guard can only ever see one of them.
      *> SR7 c) is the legal way to write "this position does not matter": "The word ANY may correspond to a
      *> selection subject of any type."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399FEW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       01 WS-B PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-A ALSO WS-B
               WHEN 1
                   DISPLAY "MATCHED-ONE-OBJECT"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb399-evaluate-more-objects-than-subjects
*> rules: [SR-14.9.13.3-2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR2: "The number of selection objects within each set of selection objects shall be
      *> equal to the number of selection subjects."  One selection subject, two selection objects.
      *>
      *> A SYNTAX RULE VIOLATION IS A COMPILE-TIME DIAGNOSTIC (§2023:4.2.2).  This used to be caught by a
      *> DEFENSIVE INDEX GUARD inside the pairing loop, which returned a BoundUnsupported into the bound
      *> tree — so the "diagnostic" arrived as an unhandled NotImplementedCobolFeatureException at RUN TIME,
      *> and only if that WHEN phrase was actually reached (kb/Work PB399).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399MORE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-A
               WHEN 1 ALSO 2
                   DISPLAY "MATCHED"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb4446-evaluate-surplus-object-undefined-name
*> rules: [SR-14.9.13.3-2]
*> portable: unverified
*>---
*> kb/Work PB4446. ISO 14.9.13.3 SR2: "The number of selection objects within each set of selection objects shall be
*> equal to the number of selection subjects." The WHEN phrase writes two objects for one subject (COBOL2106). The
*> surplus object has no subject to pair with, but it is still a reference: 8.4.2.1, "In order to use a resource, a
*> statement shall contain a reference that uniquely identifies that resource", is broken by UNDEFX, which no
*> declaration gives, and 4.2.2 requires the warning mechanism "to indicate violations of the general formats and the
*> explicit syntax rules". Fails if the count breach hides the COBOL1639 about UNDEFX (the pairing loop stopped at the
*> number of subjects and never bound the rest), or if the program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4446S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           EVALUATE WS-N
               WHEN 1 ALSO UNDEFX
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb4606-evaluate-surplus-object-bare-operand-subscript
*> rules: [SR-14.9.13.3-2, SR-8.4.2.3.3-2]
*> portable: unverified
*>---
*> kb/Work PB4606. ISO 14.9.13.3 SR2: "The number of selection objects within each set of selection objects shall be
*> equal to the number of selection subjects." The WHEN phrase writes two objects for one subject (COBOL2106). The
*> surplus object "> 1 AND WS-N (1)" has no subject to pair with, but its succeeding bare operand WS-N (1) is still a
*> reference (8.8.4.12.4 GR1 makes it the object of the abbreviated relation "> WS-N (1)"). 8.4.2.3.3 SR2, "If a
*> subscript is specified, the data description entry describing qualified-data-name-1 or the conditional variable
*> associated with qualified-condition-name-1 shall contain an OCCURS clause or shall be subordinate to a data
*> description entry that contains an OCCURS clause", refuses the subscript on the scalar 01 WS-N, and 4.2.2 requires
*> the warning mechanism "to indicate violations of the general formats and the explicit syntax rules". Fails if the
*> count breach hides the COBOL2096 (the standalone walk of the surplus object skipped a bare operand), or if the
*> program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4606B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           EVALUATE WS-N
               WHEN 1 ALSO > 1 AND WS-N (1)
                   DISPLAY "B"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb398-range-alphabet-class-mismatch
*> rules: [SR-14.9.13.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.13.3 SR3, sentence 2: "If literal-3 or identifier-3 is of class national, alphabet-name-1
      *> shall reference an alphabet that defines a national collating sequence; otherwise, alphabet-name-1
      *> shall reference an alphabet that defines an alphanumeric collating sequence." AL is declared by a plain
      *> ALPHABET clause, so it defines the ALPHANUMERIC sequence (12.3.6 SR1/SR2 make the two domains
      *> disjoint) and cannot order a national range. Reject-at omits 85 because class national does not exist
      *> there, so the program is refused for a different rule at that edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NB PIC N VALUE N"B".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-NB
               WHEN N"A" THRU N"C" IN AL DISPLAY "IN"
               WHEN OTHER                DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb398-range-alphabet-numeric-operands
*> rules: [SR-14.9.13.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.13.3 SR3, sentence 1: "Alphabet-name-1 may be specified only when the literals or identifiers
      *> specified in the THROUGH phrase are of class alphabetic, alphanumeric, or national." A NUMERIC range is
      *> ordered algebraically by 14.7.8 GR1 - "the range of values includes literal-1, literal-2, and all
      *> algebraic values between literal-1 and literal-2" - and no collating sequence takes part in it, so
      *> naming one has no meaning. kb/Work PB398: this rule had no code site at all, because the phrase it
      *> constrains could not be written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-N
               WHEN 1 THRU 9 IN AL DISPLAY "IN"
               WHEN OTHER          DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb398-range-alphabet-undeclared
*> rules: [SR-14.9.13.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.13.3 SR3 names alphabet-name-1, and 12.3.7 is where an alphabet-name is declared - the
      *> ALPHABET clause of SPECIAL-NAMES. A word that declares no alphabet supplies no collating sequence, so
      *> 14.7.8 GR2's "the collating sequence defined by that alphabet" has nothing to resolve to. Refused
      *> rather than treated as the native order: silently ordering a range by a sequence the program did not
      *> ask for is the wrong-answer half of kb/Work PB398, not its parse-error half.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NEG4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-C
               WHEN "A" THRU "M" IN NO-SUCH-ALPHA DISPLAY "IN"
               WHEN OTHER                         DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb843-range-identifier-alphabet-numeric
*> rules: [SR-14.9.13.3-3]
*> portable: unverified
*>---
      *> kb/Work PB843. `WS-LO THRU WS-HI IN AL` - the trailing IN AL names an ALPHABET (8.3.2.2: a word is
      *> only one type of user-defined word, so it is not a qualifier), so it is 14.9.13.2's
      *> `[ IN alphabet-name-1 ]` phrase and 14.9.13.3 SR3 governs it: "Alphabet-name-1 may be specified only
      *> when the literals or identifiers specified in the THROUGH phrase are of class alphabetic,
      *> alphanumeric, or national." WS-LO and WS-HI are numeric. Before PB843 the phrase was read as a
      *> qualifier and the verdict was COBOL1639 on 'WS-HIINAL' - the phrase's own rule never ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB843NEG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N  PIC 9 VALUE 5.
       01 WS-LO PIC 9 VALUE 1.
       01 WS-HI PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-N
               WHEN WS-LO THRU WS-HI IN AL DISPLAY "IN"
               WHEN OTHER                  DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
*>--- test
*> id: pb843_evaluate_symbol_decided_objects
*> rules: [SR-14.9.13.3-3, SR-14.9.13.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB843 - two EVALUATE selection-object shapes the GRAMMAR cannot decide, decided by the
      *> RESOLVED SYMBOL. ISO 8.3.2.2: "Within a source element, a given user-defined word may be used as only
      *> one type of user-defined word" - so an alphabet-name or class-name is never a data-name, and only the
      *> symbol table says which one a word is.
      *>
      *> (1) 14.9.13.2's range-expression ends `[ IN alphabet-name-1 ]`, and 14.9.13.3 SR3 admits it over
      *>     identifiers: "Alphabet-name-1 may be specified only when the literals or identifiers specified in
      *>     the THROUGH phrase are of class alphabetic, alphanumeric, or national". IN is also the
      *>     qualification connective, so `WS-HI IN AL` parses as a qualified reference; it was COBOL1639.
      *> (2) 14.9.13.3 SR5: "A selection object is a partial-expression if the leftmost portion of the
      *>     selection object is a relational operator, a class condition without the identifier, ...".
      *>     A BARE class-name / alphabet-name is that class condition; it bound as identifier-2 (COBOL1639
      *>     "not defined"), and LEADING a combined object it bound as a stand-alone condition.
      *>     SR8: the object "is treated as though it were specified as condition-2, where condition-2 is the
      *>     conditional expression that results from preceding partial-expression-1 by the selection subject".
      *>
      *> EXPECTED VALUES. ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA": a literal phrase assigns ascending
      *> positions in written order (12.3.7.4 GR7 k), so pos(M)=13, pos(C)=23, pos(A)=25. No PROGRAM
      *> COLLATING SEQUENCE is declared, so with no phrase 14.7.8 GR2's implementor arm is the NATIVE order.
      *> WS-C = "C".
      *>   A  `WS-LO THRU WS-HI IN AL`, WS-LO = "M", WS-HI = "A": 13 <= 23 <= 25            -> A-IN
      *>      (with no phrase, native "M" > "A" is an inverted range, empty by 14.7.8 GR2 -> A-OUT)
      *>   B  `"A" THRU WS-H2 IN GRP2` - GRP2 is a GROUP, so IN GRP2 stays a qualifier: WS-H2 OF GRP2 = "D",
      *>      native "A" <= "C" <= "D"                                                       -> B-IN
      *>   C  `"M" THRU WS-H2 IN GRP1 IN AL` - the first IN qualifies, the LAST names the alphabet:
      *>      WS-H2 OF GRP1 = "A", 13 <= 23 <= 25 under AL                                   -> C-IN
      *>   D  WS-X = "5", `WHEN MY-DIG` (CLASS MY-DIG IS "0" THRU "9"): 5 is a member        -> D-DIG
      *>   E  WS-Y = "Q", `WHEN MY-DIG` false, WHEN OTHER                                    -> E-OTHER
      *>   F  WS-Y = "Q", `WHEN NOT MY-DIG` - the class condition without its identifier keeps its own
      *>      [ NOT ] (8.8.4.4.2), so SR8 gives WS-Y IS NOT MY-DIG = true                   -> F-NOT-DIG
      *>   G  WS-Y = "Q", `WHEN AS1` - AS1 IS STANDARD-1; 8.8.4.4.4 GR3 a) makes an alphabet-name class
      *>      condition true when every character is in that alphabet's coded character set; "Q" is ISO 646 -> G-ASCII
      *>   H  WS-Y = "Q", WS-F = "N", `WHEN MY-DIG OR WS-F = "N"` -> WS-Y MY-DIG OR WS-F = "N"
      *>      = false OR true                                                                -> H-OR
      *>   I  WS-X = "5", WS-F = "N", `WHEN MY-DIG AND WS-F = "Y"` = true AND false, WHEN OTHER -> I-OTHER
      *>   J  WS-X ALSO WS-Y, `WHEN MY-DIG ALSO NOT MY-DIG` = true ALSO true                  -> J-BOTH
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB843SYMOBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET AS1 IS STANDARD-1
           CLASS MY-DIG IS "0" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "C".
       01 WS-X PIC X VALUE "5".
       01 WS-Y PIC X VALUE "Q".
       01 WS-F PIC X VALUE "N".
       01 WS-LO PIC X VALUE "M".
       01 WS-HI PIC X VALUE "A".
       01 GRP1.
          05 WS-H2 PIC X VALUE "A".
       01 GRP2.
          05 WS-H2 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-C
               WHEN WS-LO THRU WS-HI IN AL DISPLAY "A-IN"
               WHEN OTHER                  DISPLAY "A-OUT"
           END-EVALUATE
           EVALUATE WS-C
               WHEN "A" THRU WS-H2 IN GRP2 DISPLAY "B-IN"
               WHEN OTHER                  DISPLAY "B-OUT"
           END-EVALUATE
           EVALUATE WS-C
               WHEN "M" THRU WS-H2 IN GRP1 IN AL DISPLAY "C-IN"
               WHEN OTHER                        DISPLAY "C-OUT"
           END-EVALUATE
           EVALUATE WS-X
               WHEN MY-DIG DISPLAY "D-DIG"
               WHEN OTHER  DISPLAY "D-OTHER"
           END-EVALUATE
           EVALUATE WS-Y
               WHEN MY-DIG DISPLAY "E-DIG"
               WHEN OTHER  DISPLAY "E-OTHER"
           END-EVALUATE
           EVALUATE WS-Y
               WHEN NOT MY-DIG DISPLAY "F-NOT-DIG"
               WHEN OTHER      DISPLAY "F-DIG"
           END-EVALUATE
           EVALUATE WS-Y
               WHEN AS1   DISPLAY "G-ASCII"
               WHEN OTHER DISPLAY "G-OTHER"
           END-EVALUATE
           EVALUATE WS-Y
               WHEN MY-DIG OR WS-F = "N" DISPLAY "H-OR"
               WHEN OTHER                DISPLAY "H-OTHER"
           END-EVALUATE
           EVALUATE WS-X
               WHEN MY-DIG AND WS-F = "Y" DISPLAY "I-AND"
               WHEN OTHER                 DISPLAY "I-OTHER"
           END-EVALUATE
           EVALUATE WS-X ALSO WS-Y
               WHEN MY-DIG ALSO NOT MY-DIG DISPLAY "J-BOTH"
               WHEN OTHER                  DISPLAY "J-OTHER"
           END-EVALUATE
           GOBACK.
END PROGRAM PB843SYMOBJ.
