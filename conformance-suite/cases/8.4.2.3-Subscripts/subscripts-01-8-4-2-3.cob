      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4305-arithmetic-expression-subscript-at-85
      *> rules: [FMT-8.4.2.3.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_arithmetic_expression_subscript_2002. COBOL-85
      *>   subscripted by an integer or by a data-name or index-name
      *>   plus or minus an integer only (2002 Annex F.2 item 133).
      *>   Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NSX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCD".
           05 E PIC X OCCURS 4.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY E (I * 2)
           STOP RUN.
      *>--- test
      *> id: pb4305_arithmetic_expression_subscript_2002
      *> rules: [FMT-8.4.2.3.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 8.4.2.3.2 prints arithmetic-expression-1 as a
      *>   subscript (2002 Annex F.2 item 133). I is 1, so E (I * 2) is
      *>   the second of "ABCD" and E (I + I + 1) the third. Expected:
      *>   "BC". It fails if an expression subscript is refused or
      *>   evaluated wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305SX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCD".
           05 E PIC X OCCURS 4.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY E (I * 2) E (I + I + 1)
           GOBACK.
       END PROGRAM PB4305SX.
      *>--- test
      *> id: pb5074-negative-literal-subscript-at-85
      *> rules: [FMT-8.4.2.3.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - 1985 IV.4.3.8.2.3 SR6: "Integer-1 may be
      *>   signed and, if signed, it must be positive." -1 is signed
      *>   and negative; from 2002 it is an arithmetic expression whose
      *>   value raises EC-BOUND-SUBSCRIPT at run time (8.4.2.3.4 GR2).
      *>   Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074NSL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABC".
           05  E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Z" TO E (-1)
           STOP RUN.
      *>--- test
      *> id: pb5074-noninteger-dataname-subscript-at-85
      *> rules: [FMT-8.4.2.3.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - the edition half of
      *>   pb5074_noninteger_dataname_subscript_2002. 1985 IV.4.3.8.2.3
      *>   SR5: "Data-name-2 may be qualified and must be a numeric
      *>   elementary item representing an integer." PIC 9V9 is no
      *>   integer (1985 III.2). Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074NSD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABC".
           05  E PIC X OCCURS 3.
       01  I PIC 9V9 VALUE 2.0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY E (I)
           STOP RUN.
      *>--- test
      *> id: pb5074_noninteger_dataname_subscript_2002
      *> rules: [FMT-8.4.2.3.2, GR-8.4.2.3.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5074 - 8.4.2.3.2 prints arithmetic-expression-1 as a
      *>   subscript, and an identifier of a numeric item is one
      *>   (8.8.1.1); GR1 b) takes the subscript from its evaluation,
      *>   so I PIC 9V9 holding 2.0 selects occurrence 2. Expected:
      *>   "B". It fails if the non-integer item is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5074SD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABC".
           05  E PIC X OCCURS 3.
       01  I PIC 9V9 VALUE 2.0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY E (I)
           GOBACK.
       END PROGRAM PB5074SD.
      *>--- test
      *> id: index_name_r7_windows
      *> rules: [GR-8.4.2.3.4-1, SR-13.18.38.3-1, FMT-8.4.2.3.2, 1985-GR-IV.4.3.8.2.4-2, 1985-GR-IV.4.3.8.2.4-4]
      *> accept: [85]
      *>---
      *> kb/Work R29's legal half - 13.18.38.3 r7's windows, end-to-end: an index-name as an operand
      *> of a SUBSCRIPT expression, a SET amount, a bare RELATION operand, and PERFORM VARYING FROM.
      *> Each of these bound through the same expression arm the COMPUTE rejection now screens, so this
      *> golden is the over-rejection guard for the ArithmeticIndexWindow context threading. (An index-name
      *> INSIDE a relation's arithmetic expression, `IF IX + 1 = 4`, was listed here until kb/Work PB2018: r7
      *> and 8.8.4.2.13 name the relation's operand, not an operand of an expression, so it is the negative
      *> pb2018-index-name-in-relation-expression.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R29WIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG.
          05 T PIC 9 OCCURS 5 TIMES INDEXED BY IX.
       01 V PIC 9(4).
       01  T-E1 PIC X.
       01  V-E PIC ZZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           SET IX TO 2
           MOVE 7 TO T(IX + 1)
           MOVE T (IX + 1) TO T-E1
           DISPLAY T-E1
           SET IX UP BY 1
           IF IX = 3 DISPLAY "REL-OK" END-IF
           PERFORM VARYING V FROM IX BY 1 UNTIL V > 4
               CONTINUE
           END-PERFORM
           MOVE V TO V-E
           DISPLAY V-E.
           EXIT PROGRAM.
       END PROGRAM R29WIN.
      *>--- test
      *> id: l1c32_subscript_qualified_names
      *> rules: [SR-8.4.2.3.3-1]
      *> accept: [85]
      *>---
      *> ISO §2023:8.4.2.3.3 SR1 — the subscripted name is an ordinary qualified name (§2023:8.4.2.2)
      *>
      *> THE RULE. §2023:8.4.2.3.3 SR1: "Qualified-data-name-1 and qualified-condition-name-1 are
      *> defined in 8.4.2.2, Qualification."
      *>   cite.py: OK  §2023:8.4.2.3.3 SR1  (Syntax rules)
      *> §2023:8.4.2.3.2 prints the formats as "qualified-data-name-1 [ ( subscript ... ) ]" and
      *> "qualified-condition-name-1 [ ( subscript ... ) ]": the qualifiers (OF/IN) are
      *> written BEFORE the subscripts, and a subscript is an arithmetic expression, whose
      *> identifier may itself be a qualified name. §2023:8.4.2.2 lets a name be qualified by
      *> any higher-level name that makes it unique (CA OF G2 skips the level of E).
      *>   cite.py: OK  §2023:8.4.2.3.2   (General format)
      *>
      *> G1 and G2 both contain a table E (with condition-name CA) and a counter W, so
      *> every unqualified E, CA or W is ambiguous; only the §2023:8.4.2.2 qualification picks
      *> the table and the subscript.
      *>
      *> DERIVATION of every expected line:
      *>   MOVE "ABC1" TO G1, "XYZ2" TO G2: E OF G1 = A,B,C; W OF G1 = 1;
      *>                                    E OF G2 = X,Y,Z; W OF G2 = 2.
      *>   MOVE "Q" TO E OF G1 (W OF G2): subscript 2 -> G1 = "AQC1"
      *>   MOVE "R" TO E IN G2 (W IN G1): subscript 1 -> G2 = "RYZ2"
      *>   line 1: "AQC1 RYZ2"
      *>   S-1 CA OF E OF G1 (1): E OF G1 (1) = "A" -> T
      *>   S-2 CA OF G2 (1): E OF G2 (1) = "R" -> F
      *>   MOVE "A" TO E OF G2 (3); S-3 CA IN G2 (3): "A" -> T
      *>   S-4 CA OF G1 (W OF G2): E OF G1 (2) = "Q" -> F
      *>   line 6: E OF G2 (W OF G1) = E OF G2 (1) = "R"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C32D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 E         PIC X OCCURS 3.
             88 CA     VALUE "A".
          05 W         PIC 9.
       01 G2.
          05 E         PIC X OCCURS 3.
             88 CA     VALUE "A".
          05 W         PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC1" TO G1.
           MOVE "XYZ2" TO G2.
           MOVE "Q" TO E OF G1 (W OF G2).
           MOVE "R" TO E IN G2 (W IN G1).
           DISPLAY G1 " " G2.
           IF CA OF E OF G1 (1) DISPLAY "S-1 T" ELSE DISPLAY "S-1 F".
           IF CA OF G2 (1) DISPLAY "S-2 T" ELSE DISPLAY "S-2 F".
           MOVE "A" TO E OF G2 (3).
           IF CA IN G2 (3) DISPLAY "S-3 T" ELSE DISPLAY "S-3 F".
           IF CA OF G1 (W OF G2) DISPLAY "S-4 T" ELSE DISPLAY "S-4 F".
           DISPLAY E OF G2 (W OF G1).
           EXIT PROGRAM.
       END PROGRAM L1C32D.
      *>--- test
      *> id: pb877-subscript-on-non-table-item
      *> rules: [SR-8.4.2.3.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB877 - ISO 8.4.2.3.3 SR2, the NEGATIVE half of the rule whose POSITIVE half
      *> conformance-suite/cases/8.4.2.3-Subscripts/pb877_subscripted_subscript.cob witnesses.
      *>
      *> SR2: "If a subscript is specified, the data description entry describing qualified-data-name-1 or the
      *> conditional variable associated with qualified-condition-name-1 shall contain an OCCURS clause or shall
      *> be subordinate to a data description entry that contains an OCCURS clause." PLAIN below satisfies
      *> NEITHER half - it carries no OCCURS clause and no ancestor of it does - so no subscript may be written
      *> on it, at any edition. Nothing in 8.4.2.3.3 SR5's seven exceptions is about writing a subscript; SR5 is
      *> about OMITTING one.
      *>
      *> WHY THE CODE MATTERS AND NOT MERELY THE REJECTION. Before PB877 this drew COBOL0899, "a reference
      *> shape WiseOwl COBOL does not yet implement as a receiver" - a PROMISE, about source no edition of the
      *> standard will ever admit - and the identical reference on the SENDING side compiled clean and aborted at
      *> run time, where 4.2.2 requires a compile-time mechanism. COBOL2096 names the rule on both sides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB877NONTABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
         02 G2          OCCURS 3.
           03 X         PIC 9.
       01 PLAIN         PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           MOVE 1 TO PLAIN (1)
           STOP RUN.
      *>--- test
      *> id: pb877_subscripted_subscript
      *> rules: [SR-8.4.2.3.3-2, SR-8.4.2.3.3-3, GR-8.4.2.3.4-1, FMT-8.4.2.3.2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4609: accept is 2023, not 2014 (PB4577 had it at 2014). `SEARCH ALL T-E (T-N (1))` writes an enclosing table's subscript on SEARCH
      *> identifier-1, which the 2002 text, the 2009 committee draft and the 2014 FCD 1.0 (14.9.34.2 ALL FORMATS rule 1) refuse ("Identifier-1 shall
      *> not be subscripted or reference modified") and only COBOL-2023 permits (14.9.37.3 SR2, SR3): construct
      *> search-identifier-1-enclosing-subscript-2023. The legal spelling of the same search at every edition is the bare one
      *> (conformance:cases/14.9.37-SEARCH/pb4577_search_bare_nested_table_85).
      *> kb/Work PB877 - a SUBSCRIPT that is itself a SUBSCRIPTED IDENTIFIER, on every side of a statement.
      *>
      *> THE RULE. ISO/IEC 1989:2023 8.4.2.3.2 prints the `subscript` general format as exactly three
      *> alternatives - ALL, arithmetic-expression-1, and index-name-1 [ {+|-} integer-1 ] - and 8.8.1.1
      *> defines an arithmetic expression as, among other things, "an identifier referencing a numeric data
      *> item". 8.4.3.1.2 Format 2 makes that identifier a qualified-data-name-WITH-SUBSCRIPTS, and
      *> 8.4.2.3.3 SR2 says when it may carry them: the entry "shall contain an OCCURS clause OR SHALL BE
      *> SUBORDINATE TO a data description entry that contains an OCCURS clause". X below carries no OCCURS
      *> clause of its own and is subordinate to one, so X(1) is a legal identifier and therefore a legal
      *> arithmetic-expression-1 subscript. 8.4.2.3.3 SR3 fixes the COUNT - one subscript per OCCURS clause
      *> in the description of the table element - so Y (X(1)) writes exactly ONE subscript, not two.
      *>
      *> Every expected value below is computed from the rules, never from a run:
      *>   8.4.2.3.4 GR1b - the subscript is THE RESULT of evaluating arithmetic-expression-1, so with
      *>                    X(1) = 2 the reference Y (X(1)) selects occurrence 2, identically to Y (2).
      *>   14.9.25.4 GR4  - MOVE ALL "A" TO G2(1) is a group move: 12 character positions filled with "A".
      *>   14.9.20.4     - INITIALIZE with no REPLACING sets each elementary item to the value its category
      *>                    takes: a numeric item to ZERO, an alphanumeric item to SPACE.
      *>
      *> The first pair of lines is the shape of GnuCOBOL's run_initialize:298, which battery #77 caught
      *> regressing to COBOL0899 - INITIALIZE Y (X(1)) beside INITIALIZE Y (2) in one program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB877SUBSCRIPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
         02 G2          OCCURS 3.
           03 X         PIC 9.
           03 Y.
             04 Y-REC   OCCURS 5.
              05  Y1    PIC 9 VALUE 9.
              05  Y2    PIC X VALUE 'Y'.
           03 Z         PIC X VALUE 'Z'.
       01 T.
         02 T-G         OCCURS 2.
           03 T-N       PIC 9.
           03 T-E       OCCURS 4 ASCENDING KEY IS T-K INDEXED BY TX.
             04 T-K     PIC 9.
             04 T-V     PIC X.
       01 P             PIC X(8) VALUE "ABCDEFGH".
       01 W             PIC X(2).
       01 N             PIC 9(2).
       01 R             PIC X(4).
       01 I             PIC 9.
       PROCEDURE DIVISION.
      *> 1. The differential's own shape: a literal subscript and a subscripted-identifier subscript,
      *>    on the SAME receiving operand, in one program. G is 36 positions: three 12-position G2
      *>    occurrences of X(1) + Y(10) + Z(1).
       PB4305-LEAD.
           MOVE ALL "A" TO G2(1)
           MOVE ALL "B" TO G2(2)
           MOVE ALL "C" TO G2(3)
           INITIALIZE Y (2)
           DISPLAY "1 " G
           MOVE ALL "A" TO G2(1)
           MOVE ALL "B" TO G2(2)
           MOVE ALL "C" TO G2(3)
           MOVE 2       TO X(1)
           INITIALIZE Y (X(1))
           DISPLAY "2 " G
      *> 2. One receiving family per line, each selecting occurrence 3 through X(1) = 3, read back with
      *>    the literal subscript 3 so the witness is never the same reference shape it verifies.
           MOVE ALL "A" TO G2(1)
           MOVE ALL "B" TO G2(2)
           MOVE ALL "C" TO G2(3)
           MOVE 3       TO X(1)
           MOVE "R"     TO Y2 OF Y-REC (X(1), 2)
           DISPLAY "3 MOVE     " Y2 OF Y-REC (3, 2)
           MOVE 1       TO Y1 OF Y-REC (X(1), 3)
           ADD  4       TO Y1 OF Y-REC (X(1), 3)
           DISPLAY "4 ADD      " Y1 OF Y-REC (3, 3)
           COMPUTE Y1 OF Y-REC (X(1), 4) = 7
           DISPLAY "5 COMPUTE  " Y1 OF Y-REC (3, 4)
           STRING "S" DELIMITED BY SIZE INTO Y2 OF Y-REC (X(1), 5)
           DISPLAY "6 STRING   " Y2 OF Y-REC (3, 5)
           UNSTRING P DELIMITED BY "B" INTO Y2 OF Y-REC (X(1), 1)
           DISPLAY "7 UNSTRING " Y2 OF Y-REC (3, 1)
      *> 3. The SENDING side of the same shape - it compiled clean and aborted at run time before PB877.
      *>    Y2 OF Y-REC (3,2) holds "R" from line 3; occurrence 3 - 1 = 2 holds the "B" the group move put
      *>    there, which is 8.4.2.3.4 GR1b's "result of the evaluation" over a compound expression.
           DISPLAY "8 SEND     " Y2 OF Y-REC (X(1), 2)
           DISPLAY "9 RELATIVE " Y2 OF Y-REC (X(1) - 1, 2)
      *> 4. The subscripted identifier in the other two positions that read a subscript list: a
      *>    reference-modification leftmost character position (8.4.3.3) and an intrinsic-function
      *>    argument (15.3). P (3:2) is "CD"; Y OF G2 (3) is the 10-position group.
           MOVE P (X(1):2) TO W
           DISPLAY "A REFMOD   " W
           COMPUTE N = FUNCTION LENGTH (Y OF G2 (X(1)))
           DISPLAY "B FUNCARG  " N
      *> 5. SEARCH ALL reads identifier-1's subscript list as SOURCE TEXT (14.9.37.3 SR8/SR9), through the
      *>    same splitter - so its OUTER subscript may be a subscripted identifier too. T-G(1) carries the
      *>    keys 1..4 against "a".."d" and T-G(2) the same keys against "w".."z"; T-N(1) = 2 selects
      *>    T-G(2), so the key 3 is found at its occurrence 3 and T-V there is "y". Reading "c" would mean
      *>    the outer subscript had been lost.
      *>    The subject writes ONLY the enclosing occurrence: 14.9.37.3 SR2 says "identifier-1 shall not be
      *>    subscripted at the level for which the SEARCH is applicable", and 8.4.2.3.3 SR5 a) exempts "the
      *>    subject of a SEARCH statement" from the one-subscript-per-OCCURS count for that reason - the
      *>    searched occurrence is the one the statement itself varies TX over (14.9.37.4 GR1). The WHEN
      *>    operands DO carry TX, because SR8 requires them to.
           MOVE 2 TO T-N (1)
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
              MOVE I TO T-K (1, I)
              MOVE I TO T-K (2, I)
           END-PERFORM
           MOVE "a" TO T-V (1, 1)
           MOVE "b" TO T-V (1, 2)
           MOVE "c" TO T-V (1, 3)
           MOVE "d" TO T-V (1, 4)
           MOVE "w" TO T-V (2, 1)
           MOVE "x" TO T-V (2, 2)
           MOVE "y" TO T-V (2, 3)
           MOVE "z" TO T-V (2, 4)
           MOVE "none" TO R
           SEARCH ALL T-E (T-N (1))
               AT END MOVE "miss" TO R
               WHEN T-K (T-N (1), TX) = 3
                    MOVE T-V (T-N (1), TX) TO R
           END-SEARCH
           DISPLAY "C SEARCH   " R
           GOBACK.
       END PROGRAM PB877SUBSCRIPT.
      *>--- test
      *> id: pb877-subscript-count-mismatch
      *> rules: [SR-8.4.2.3.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB877 - ISO 8.4.2.3.3 SR3, the COUNT half of the same rule.
      *>
      *> SR3: "Except as defined in Syntax rule 5, when a reference is made to a table element, the number of
      *> subscripts shall equal the number of OCCURS clauses in the description of the table element being
      *> referenced." X below is subordinate to exactly ONE OCCURS clause, so X (1, 2) writes one subscript too
      *> many, at every edition. SR5's seven exceptions all admit an OMITTED subscript list (a SEARCH subject, a
      *> REDEFINES clause, an OCCURS KEY IS phrase, a SORT key or table subject, a screen entry's FROM/TO/USING
      *> phrase, a report SUM addend); none of them admits an extra one.
      *>
      *> This is the shape PB877's own defect MANUFACTURED out of legal source: the declaration-informed '('
      *> splitter asked DataItem.IsTable, SR2's first half only, so `Y (X(1))` - one subscript - was read as the
      *> two subscripts `Y (X) (1)` and rejected here. The rule now decides both directions from one predicate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB877COUNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
         02 G2          OCCURS 3.
           03 X         PIC 9 VALUE 4.
       PROCEDURE DIVISION.
           DISPLAY X (1, 2)
           STOP RUN.
      *>--- test
      *> id: pb1472-all-subscript-index-name-other-table
      *> rules: [SR-8.4.2.3.3-4]
      *> portable: unverified
      *>---
      *> ISO 8.4.2.3.3 SR4: "Index-name-1 shall correspond to a data description entry in the hierarchy of the
      *> table being referenced that contains an INDEXED BY phrase specifying that index-name." IXA is declared on
      *> T1, not in E2's hierarchy (T2 / R2 / E2), so E2(IXA, ALL) is refused exactly as E2(IXA, 1) is (COBOL1961).
      *> Before kb/Work PB1472 the table(ALL) argument of an intrinsic function rendered its non-ALL subscripts
      *> through a reader that carried no index-name collector, so this compiled clean and read through IXA's
      *> occurrence number of the OTHER table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1472ALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC 9 OCCURS 3 INDEXED BY IXA.
       01 T2.
          05 R2 OCCURS 3 INDEXED BY IXB.
             10 E2 PIC 9 OCCURS 3 VALUE 2.
       PROCEDURE DIVISION.
           SET IXA TO 2.
           DISPLAY FUNCTION SUM(E2(IXA, ALL)).
           STOP RUN.
      *>--- test
      *> id: pb459-index-name-not-in-table
      *> rules: [SR-8.4.2.3.3-4, GR-14.9.39.4-1, GR-14.9.39.4-2]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 8.4.2.3.3 syntax rule 4 - "Index-name-1 shall correspond to a data description entry in the
      *> hierarchy of the table being referenced that contains an INDEXED BY phrase specifying that index-name."
      *> IX1 is the index of T1; E2 is an element of T2. The reference E2 (IX1) therefore names no occurrence of
      *> the table it subscripts, and the rule is a SYNTAX rule, so it is a compile-time diagnostic at every
      *> edition - 8.4.2.3.3 SR4 is unchanged text from COBOL-85 onward.
      *>
      *> kb/Work PB459: 14.9.39.4 GR1 exists so the rest of the SET clause can say "that table" ("Index-names are
      *> associated with a given table by being specified in the INDEXED BY phrase of the OCCURS clause for that
      *> table"), and the association WAS built - DataItem.IndexNames - but outside SEARCH nothing read it. So this
      *> program compiled clean and wrote 77 through an unrelated table's occurrence number, with no diagnostic at
      *> any stage and no run-time symptom either.
      *>
      *> Refused in BOTH dialect lanes (strict and --permissive), and the diagnostic says why: the reference has a
      *> perfectly computable occurrence number, so accepting it under a leniency would silently read or write the
      *> wrong table element. There is no coercion to offer that is not a wrong answer.
      *>
      *> The SET on the line above is the CONTROL and must NOT be diagnosed: 14.9.39.4 GR2 a) 3. b/c make
      *> SET IX1 TO IX2 - an index-name of one table set from an index-name of another - legal, and GR2 a) 1. c
      *> ends "even if that occurrence is not a valid occurrence within this table". Only the SUBSCRIPT is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB459IXNOTIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC 9(2) OCCURS 5 TIMES INDEXED BY IX1.
       01 T2.
          05 E2 PIC 9(2) OCCURS 9 TIMES INDEXED BY IX2.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX2 TO 8
           SET IX1 TO IX2
           SET IX1 TO 3
           MOVE 77 TO E2 (IX1)
           STOP RUN.
