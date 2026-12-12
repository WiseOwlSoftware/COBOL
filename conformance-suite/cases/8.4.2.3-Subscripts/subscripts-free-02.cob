*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb201_position_operand_carriers
*> rules: [GR-8.4.2.3.4-1, GR-8.4.2.3.4-2, SR-8.4.3.3.3-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB201 - THE CARRIER axis of a position operand; the twin of
      *> pb170_position_operand_legal_shapes, which pins the CLASS axis.
      *> ISO 8.8.1.1 admits "an identifier referencing a numeric data item" and
      *> 8.4.2.3.2 makes a subscript arithmetic-expression-1, so EVERY numeric
      *> carrier is legal in the position; 8.4.3.3.3 rule 4 ("leftmost-position
      *> and length shall be arithmetic expressions") carries the same rule to a
      *> reference-modification bound. 8.4.2.3.4 GR1b makes the subscript "the
      *> result of the evaluation of arithmetic-expression-1", so an INTEGRAL
      *> float value selects its occurrence and raises nothing.
      *> ReferenceResolver.PositionRead emitted CobolTable.Occ(<field>) and bet on
      *> C# overload resolution, whose overload set is long/string only. MEASURED
      *> on e4850fc7 (the DEFAULT strict lane, not a leniency):
      *>   E(W-FL) FLOAT-LONG   -> CS1503 cannot convert from 'double' to 'long'
      *>   E(W-BIG) PIC 9(20)   -> CS1503 cannot convert from 'System.Int128' ...
      *>   E(W-U) BINARY-DOUBLE UNSIGNED -> CS1503 ... from 'ulong' to 'long'
      *>   W-W(W-FL:2)          -> CS1503 ... from 'double' to 'long'
      *> Expected values are computed from the occurrence numbers below over
      *> T = "ABCD" and W-W = "ABCDE": 3->C, 2->B, 4->D, 1->A; W-W(3:2) = "CD"
      *> and W-W(4:2) = "DE".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB201CARRIERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-FL  USAGE FLOAT-LONG.
       01 W-FS  USAGE FLOAT-SHORT.
       01 W-BIG PIC 9(20) USAGE COMP.
       01 W-U   USAGE BINARY-DOUBLE UNSIGNED.
       01 W-W   PIC X(5) VALUE "ABCDE".
       01 W-R   PIC X.
       01 W-R2  PIC X(2).
       01 T.
          05 E PIC X OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCD" TO T
           MOVE 3 TO W-FL
           MOVE 2 TO W-FS
           MOVE 4 TO W-BIG
           MOVE 1 TO W-U
           MOVE E(W-FL)     TO W-R
           DISPLAY "FLOATLONG=" W-R
           MOVE E(W-FS)     TO W-R
           DISPLAY "FLOATSHORT=" W-R
           MOVE E(W-BIG)    TO W-R
           DISPLAY "WIDE=" W-R
           MOVE E(W-U)      TO W-R
           DISPLAY "ULONG=" W-R
           MOVE W-W(W-FL:2) TO W-R2
           DISPLAY "REFMODFLOAT=" W-R2
           MOVE W-W(W-BIG:2) TO W-R2
           DISPLAY "REFMODWIDE=" W-R2
           GOBACK.
END PROGRAM PB201CARRIERS.
*>--- test
*> id: pb136_subscript_expressions
*> rules: [GR-8.4.2.3.4-1, GR-8.8.1.2-5, FMT-8.4.2.3.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB136 - the subscript splitter and quotient evaluation. (1) The spec's own NOTE 2 form:
      *> a depth-0 '(' after an identifier starts a NEW subscript segment when the name carries no OCCURS
      *> (XCOUNTER), so `DOG (XCOUNTER (- YCOUNTER + 3))` is subscripts [3, 2] -> 77 (it was rejected
      *> with a wrong-subscript-count error); after a TABLE name the '(' is the name's own subscript, so
      *> `DOG (BAKER (I) 3)` stays [BAKER(I), 3] -> 66 (declaration-informed splitting - the ambiguity
      *> 8.4.2.3.2 leaves to the declarations). (2) A quotient-bearing subscript routes to the D18 exact
      *> evaluator unconditionally: (3+4)/2 = 3.5 - with EC-BOUND-SUBSCRIPT checking ON this raises the
      *> GR1b fatal (probed: "subscript value 3.500000000 is not an integer"); checking OFF (here) takes
      *> the DOCUMENTED lenient truncation to occurrence 3 -> 88. The old splice was C# integer division
      *> over long reads - the same 3 by accident of truncation, with no exact evaluation and no raise
      *> ever possible.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          02 R1 OCCURS 4.
             03 DOG PIC 9(2) OCCURS 4.
       01 G2.
          02 BAKER PIC 9 OCCURS 5.
       01 XCOUNTER PIC 9 VALUE 3.
       01 YCOUNTER PIC 9 VALUE 1.
       01 W-A PIC 9(4) VALUE 3.
       01 W-B PIC 9(4) VALUE 4.
       01 E1.
          02 E PIC 9(2) OCCURS 9.
       01 I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 77 TO DOG(3, 2)
           DISPLAY "N2=" DOG (XCOUNTER (- YCOUNTER + 3))
           MOVE 2 TO BAKER(2)
           MOVE 66 TO DOG(2, 3)
           DISPLAY "TS=" DOG (BAKER (I) 3)
           MOVE 88 TO E(3)
           DISPLAY "Q-LENIENT=" E ((W-A + W-B) / 2)
           GOBACK.
END PROGRAM SUB3.
*>--- test
*> id: pb50_figurative_zero_position_expressions
*> rules: [GR-8.4.2.3.4-1, SR-8.4.3.3.3-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 8.8.1.1: "An arithmetic expression may be ... an identifier
      *> referencing a numeric data item, a numeric literal, THE FIGURATIVE
      *> CONSTANT ZERO (ZEROS, ZEROES) ..."; 8.4.2.3.2 makes a subscript an
      *> arithmetic expression and 8.4.3.3.3 SR4 makes both reference-
      *> modification positions arithmetic expressions. So every line below is
      *> legal source, and each ABORTED AT RUN TIME before fix-queue PB50 with
      *> "a COBOL feature that is not yet implemented was reached".
      *>
      *> TWO CAUSES, NEITHER THE ONE THE QUEUE ENTRY NAMED. The entry blamed a
      *> missing arm in ReferenceResolver.RenderSegment's token switch; PB42 had
      *> already widened that switch's `default:` to route everything
      *> unrenderable to the D18 materializer, so no arm was missing. What was:
      *>   (a) the SUB_IDENTIFIER arm returned null instead of routing to D18 -
      *>       SUBSCRIPT mode has no ZERO token, so the figurative arrives as a
      *>       plain identifier, resolves to no data item, and that early return
      *>       was the ONE place in the renderer deciding a segment was
      *>       unrenderable without asking D18; and
      *>   (b) SubscriptExpressionFragment - the D18 re-parse itself - did not
      *>       apply ZeroTokenRewriter, so even once routed there the bare ZERO
      *>       could not match arithmeticExpression.
      *> Both had to go for either symptom to work.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB50FIGZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 E PIC X(4) OCCURS 3 TIMES.
       01 T  PIC X(4).
       01 IX PIC 9(2) VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "aaaa" TO E(1).
           MOVE "bbbb" TO E(2).
           MOVE "cccc" TO E(3).
      *> 1-2 - the controls: a literal and a data-name subscript, which always
      *> worked and must keep working (the renderer's fast path).
           MOVE E(1) TO T.
           DISPLAY "1=[" T "]".
           MOVE E(IX + 1) TO T.
           DISPLAY "2=[" T "]".
      *> 3-4 - the figurative in a SUBSCRIPT. ZEROS/ZEROES are the same constant
      *> (8.3.3.6.4), so both spellings are asserted.
           MOVE E(ZERO + 2) TO T.
           DISPLAY "3=[" T "]".
           MOVE E(ZEROS + 3) TO T.
           DISPLAY "4=[" T "]".
      *> 5-7 - the figurative in both REFERENCE-MODIFICATION positions. The
      *> ref-mod symptom reaches the same renderer by a different route and with
      *> a different token type, so it is asserted separately from the subscript.
           MOVE FUNCTION UPPER-CASE("abcdef") (2:3) TO T.
           DISPLAY "5=[" T "]".
           MOVE FUNCTION UPPER-CASE("abcdef") (ZERO + 2:3) TO T.
           DISPLAY "6=[" T "]".
           MOVE FUNCTION UPPER-CASE("abcdef") (2:ZERO + 3) TO T.
           DISPLAY "7=[" T "]".
           GOBACK.
END PROGRAM PB50FIGZERO.
*>--- test
*> id: pb6662_binary_capacity_subscript_past_long
*> rules: [GR-8.4.2.3.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:8.4.2.3.4 GR2: "The value of a subscript shall be a positive integer. … If the value of the
      *> subscript is not a positive integer or is less than one or is greater than the highest permissible
      *> occurrence number, the EC-BOUND-SUBSCRIPT exception condition is set to exist."
      *>
      *> A, B, C and D are PIC 9(5) COMP-5: a 4-byte unsigned container owns its whole range (to 4294967295), so
      *> 2147483648 is a legal value though it exceeds the PICTURE's five digits. The subscript A * B * C + D is
      *> 2**31 * 2**31 * 4 + 5 = 2**64 + 5 = 18446744073709551621, past a 64-bit long, whose wrap would give 5 and
      *> address T(5), inside the 8 occurrences, with no condition. The value is the expression's value, far past those 8, so the
      *> condition exists and the declarative runs. Fails when the bound of a COMP-5 read is its PICTURE's digits.
      >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6662SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(2) OCCURS 8 TIMES.
       01 A PIC 9(5) COMP-5 VALUE 2147483648.
       01 B PIC 9(5) COMP-5 VALUE 2147483648.
       01 C PIC 9(5) COMP-5 VALUE 4.
       01 D PIC 9(5) COMP-5 VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE T (A * B * C + D) TO R.
           DISPLAY "AFTER".
           GOBACK.
END PROGRAM PB6662SUB.
*>--- test
*> id: ec_bound_subscript
*> rules: [GR-8.4.2.3.4-2, GR-14.6.13.1.3-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:8.4.2.3.4 GR2: "The value of a subscript shall be a positive integer. … If the value of the
      *> subscript is not a positive integer or is less than one or is greater than the highest permissible
      *> occurrence number, the EC-BOUND-SUBSCRIPT exception condition is set to exist." Table 13: Fatal, so
      *> the declarative runs and RESUME AT NEXT STATEMENT (§2023:14.9.33) keeps the run unit alive past it.
      *>
      *> T has 3 occurrences and the subscript is 5. With checking OFF the reference reads a scratch slot and
      *> continues — a conforming implementor choice, since §2023:13.18.38.4 GR7 leaves out-of-bounds occurrence
      *> content undefined; what checking ON adds is the NAMED condition and the chance to handle it. Before
      *> this fix the out-of-range read was silent at every checking state.
      >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECBSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(2) OCCURS 3 TIMES.
       01 IDX PIC 9(2) VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE T (IDX) TO R.
           DISPLAY "AFTER".
           GOBACK.
END PROGRAM ECBSUB.
*>--- test
*> id: pb1016-constant-length-subscript-on-non-table
*> rules: [SR-8.4.2.3.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1016 - ISO 8.4.2.3.3 SR2 over a constant entry's LENGTH OF operand (13.10, 2002+).
      *> SR2: "If a subscript is specified, the data description entry describing qualified-data-name-1 ...
      *> shall contain an OCCURS clause or shall be subordinate to a data description entry that contains an
      *> OCCURS clause." PLAIN has neither, so LENGTH OF PLAIN (1) is not a legal operand. 13.10.3 SR3 ("All
      *> subscripts of data-name-1 and data-name-2 shall be literals") is satisfied - it constrains the FORM of
      *> a subscript, not whether one may be written. Before PB1016 this compiled and KL was 7.
      *> Rejected by the ONE procedure-division screen, COBOL2096. (85 has no constant entry at all.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1016NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PLAIN PIC X(7).
       01 KL CONSTANT AS LENGTH OF PLAIN (1).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb1016_constant_length_subscripts
*> rules: [SR-8.4.2.3.3-2, SR-8.4.2.3.3-5, SR-13.10.3-3, GR-13.10.4-3, GR-13.10.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1016 - CONSTANT AS LENGTH OF data-name-2 WITH SUBSCRIPTS (ISO 13.10, 2002).
      *> 13.10.3 SR3: "All subscripts of data-name-1 and data-name-2 shall be literals." - so a subscript may
      *> be written on data-name-2, and 8.4.2.3.3 decides WHERE and HOW MANY: SR2 (only on an item that has, or
      *> is subordinate to, an OCCURS clause) and SR3 (one subscript per OCCURS clause). Every subscript below is
      *> legal - the count equals the OCCURS depth - including the one hung off a QUALIFICATION
      *> (CELL OF ROWX (3 2)), which the constant binder used to neither check nor count.
      *> 13.10.4 GR6: the value is that of the LENGTH function over data-name-2 - a subscript never changes it,
      *> since every occurrence shares one description:
      *>   K1 = 4    CELL is PIC X(4)
      *>   K2 = 8    ROWX holds CELL OCCURS 2: 2 x 4
      *>   K3 = 4    CELL again, qualified, subscripts written after the qualifier
      *>   K4 = 24   T holds ROWX OCCURS 3: 3 x 8 (an unsubscripted non-table group)
      *> The negative halves: negative/pb1016-constant-length-subscript-on-non-table (SR2) and
      *> negative/pb1016-constant-length-subscript-count (SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1016CONSTLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 ROWX OCCURS 3.
             10 CELL PIC X(4) OCCURS 2.
       01 K1 CONSTANT AS LENGTH OF CELL (1, 2).
       01 K2 CONSTANT AS LENGTH OF ROWX (2).
       01 K3 CONSTANT AS LENGTH OF CELL OF ROWX (3 2).
       01 K4 CONSTANT AS LENGTH OF T.
       PROCEDURE DIVISION.
           DISPLAY "K1=" K1 " K2=" K2 " K3=" K3 " K4=" K4.
           GOBACK.
END PROGRAM PB1016CONSTLEN.
*>--- test
*> id: pb1016-constant-length-subscript-count
*> rules: [SR-8.4.2.3.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1016 - ISO 8.4.2.3.3 SR3 over a constant entry's LENGTH OF operand (13.10, 2002+).
      *> SR3: "the number of subscripts shall equal the number of OCCURS clauses in the description of the table
      *> element being referenced". CELL is subordinate to TWO OCCURS clauses and ONE subscript is written - hung
      *> off the qualification, the spelling the constant binder's private suffix walk never looked at.
      *> Rejected by the ONE procedure-division screen, COBOL2097. (85 has no constant entry at all.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1016NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 ROWX OCCURS 3.
             10 CELL PIC X(4) OCCURS 2.
       01 KC CONSTANT AS LENGTH OF CELL OF ROWX (1).
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb6598-initialize-dynamic-table-element-not-subscripted
*> rules: [SR-8.4.2.3.3-5]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:8.4.2.3.3 SR5: "Each table element reference shall be subscripted except when such reference
*> appears" - as a SEARCH subject, in a REDEFINES clause, in an OCCURS KEY IS phrase, in a SORT key or table
*> subject, in a screen FROM/TO/USING clause, or as a SUM addend. INITIALIZE's identifier-1 is none of them, and an
*> OCCURS DYNAMIC entry is a table element like an OCCURS integer entry. §2023:14.9.20.4 GR10 ("When a group
*> containing a dynamic-capacity table is initialized") initializes the whole table through a GROUP that contains
*> it; it admits no unsubscripted reference to the element. The compiler admitted `INITIALIZE WS-ROW` for a
*> dynamic-capacity table alone, while the same reference in a MOVE, and the fixed-table INITIALIZE, drew
*> COBOL2270 (kb/Work PB6598). OCCURS DYNAMIC is a 2014 introduction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6598NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-ROW OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2.
             10 WS-NAME PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE WS-ROW.
           STOP RUN.
*>--- test
*> id: pb681-table-element-not-subscripted
*> rules: [SR-8.4.2.3.3-5]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:8.4.2.3.3 SR5: "Each table element reference shall be subscripted except when such reference
*> appears" - as a SEARCH subject, in a REDEFINES clause, in an OCCURS KEY IS phrase, in a SORT key or table
*> subject, in a screen FROM/TO/USING clause, or as a SUM addend. A MOVE sending operand is none of them. The
*> reference resolver returned an UNREPORTED null for the omitted list, so `MOVE E TO B` over a two-dimensional
*> table element compiled clean and aborted the run unit at the MOVE; the condition-name arm (a level 88 under
*> a table element, SET/IF with no subscript) was the same null through the second resolver entry. The rule is
*> written the same way at every edition. COBOL2270 (kb/Work PB681).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB681NTES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC X(8).
       01  T.
           05 R OCCURS 3.
              10 E PIC X OCCURS 3.
                 88 E-Y VALUE "Y".
       PROCEDURE DIVISION.
           MOVE E TO B.
           SET E-Y TO TRUE.
           DISPLAY B.
           STOP RUN.
*>--- test
*> id: pb1030-all-subscript-outside-function
*> rules: [SR-8.4.2.3.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1030 - ISO 8.4.2.3.3 SR6: "The subscript ALL may be used only" in an
      *> intrinsic function argument or a SORT table's rightmost subscript. A MOVE receiver is
      *> neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1030B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 E PIC X OCCURS 5.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
           MOVE "Z" TO E (ALL).
           STOP RUN.
*>--- test
*> id: pb1473-table-sort-all-not-rightmost
*> rules: [SR-8.4.2.3.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1473 - THE SUBSCRIPT ALL OF A TABLE SORT'S SUBJECT STANDS ONLY AS ITS RIGHTMOST OR ONLY SUBSCRIPT.
      *>   cite.py --check 8.4.2.3.3 "as the rightmost or only subscript of a table in the table format of a SORT
      *>     statement. This is equivalent to omitting the rightmost or only subscript in this context." -> OK
      *>     §2023:8.4.2.3.3 SR6
      *>   cite.py --check 14.9.40.3 "Subscripting shall be specified in accordance with 8.4.2.3, Subscripts."
      *>     -> OK §2023:14.9.40.3 SR13
      *> E2 lies in R2 OCCURS 2, so `SORT E2(1, ALL)` is the legal spelling (the legal twin is
      *> 2002/pb1055_table_sort_nested_subject, leg 2) while ALL in the FIRST of two positions names no table the
      *> statement could sort. Each statement is refused (COBOL2363); with the nested-subject binding landed
      *> (kb/Work PB1055) an unscreened ALL would have compiled and sorted, which is why the position is pinned here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1473NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2.
          05 R2 OCCURS 2.
             10 E2 PIC 9 OCCURS 3.
       01 T3.
          05 P3 OCCURS 2.
             10 Q3 OCCURS 2.
                15 E3 PIC 9 OCCURS 2.
       PROCEDURE DIVISION.
       MAIN.
           SORT E2(ALL, 1) DESCENDING
           SORT E3(ALL, 1, 2) ASCENDING
           SORT E3(1, ALL, 2) ASCENDING
           STOP RUN.
