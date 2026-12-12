*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6488-s2-corr-refmod-2002
*> rules: [SR-14.9.25.3-12]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb390-move-corr-reference-modified, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> kb/Work PB390 - ISO 14.9.25.3 SR12's SECOND half: "Identifier-3 and identifier-4 shall specify group
*> data items AND SHALL NOT BE REFERENCE-MODIFIED." Only the first half was ever checked. The second was
*> assumed away by a code comment claiming a group "cannot" be reference-modified - false: a group item is
*> reference-modifiable and has its own golden (conformance-suite/cases/8.4.3.3-Reference-modification/pb70_group_reference_modification).
*> 8.4.3.3.4 GR6 makes the result "an elementary data item", which is why the arithmetic spellings
*> (14.9.2.3 SR6 / 14.9.44.3 SR6, whose operands shall be group items) refuse it too.
*> Measured before the fix: this program COMPILED and RAN, moving the WHOLE group with the reference
*> modifier silently discarded - a wrong answer, not a loud one.
IDENTIFICATION DIVISION.
PROGRAM-ID. P6488S2CORRREFMOD2002.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 A PIC X(3) VALUE "ABC".
   05 B PIC X(3) VALUE "DEF".
01 G2.
   05 A PIC X(3) VALUE SPACES.
   05 B PIC X(3) VALUE SPACES.
PROCEDURE DIVISION.
MAIN.
    MOVE CORRESPONDING G1(1:3) TO G2.
    STOP RUN.
*>--- test
*> id: pb391-move-binary-long-to-alphanumeric-written
*> rules: [SR-14.9.25.3-13]
*> portable: unverified
*>---
*> kb/Work PB391 (second half) - THE CONTRAST CONTROL FOR 14.9.25.3 SR8 UNDER CORRESPONDING.
*> SR8 - "If identifier-1 references a data item described with usage binary-char, binary-short, binary-long,
*> or binary-double, identifier-2 shall reference a numeric or numeric-edited item." It is one of the two
*> rules 14.9.25.3 SR10 explicitly defers to ("for all other cases not described in Syntax rules 8 and 9"),
*> so it governs BEFORE table 16 and table 16 can never answer it: to the table a BINARY-LONG item is an
*> ordinary Numeric / Integer row member, and Numeric / Integer -> Alphanumeric is "Yes".
*> 14.7.6 rule 2 sends the CORRESPONDING pairing question to "the rules for the MOVE statement", which is
*> this rule too - so the positive golden 2002/pb391_corresponding_rule2_sr8_binary pins the SILENCE for
*> exactly this operand pair: KX (USAGE BINARY-LONG) namesake KX (PIC X(5)) is not a corresponding pair and
*> the receiver keeps ZZZZZ, with no diagnostic.
*> This program writes the SAME two items as an EXPLICIT MOVE, where the rule is a "shall" and 4.2.2
*> paragraph 2 requires a compile-time mechanism: COBOL0819. A regression that made CORRESPONDING start
*> diagnosing, or made the written MOVE stop, breaks exactly one of the pair.
*> Before PB391's second half the two askers disagreed the OTHER way round: the written MOVE was refused
*> here while MOVE CORRESPONDING paired the same two items and overwrote the receiver with 00000.
*> Below 2002 the BINARY-LONG usage is itself introduction-gated, a different rule and a different verdict,
*> so this program is reject-at 2002 and later only.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB391MOVEBLX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 KX USAGE BINARY-LONG VALUE 42.
01 G2.
   05 KX PIC X(5) VALUE "ZZZZZ".
PROCEDURE DIVISION.
MAIN.
    MOVE KX OF G1 TO KX OF G2.
    STOP RUN.
*>--- test
*> id: pb391-move-noninteger-to-national-written
*> rules: [SR-14.9.25.3-13]
*> portable: unverified
*>---
*> kb/Work PB391 - THE CONTRAST THAT PROVES RULE 2 IS A DELEGATION AND NOT A WEAKENING.
*> ISO 14.7.6 rule 2 sends the CORRESPONDING pairing question to "the rules for the MOVE statement", and a
*> pair the MOVE rules refuse simply DOES NOT CORRESPOND - a silent non-selection, with no diagnostic. The
*> positive golden 2023/pb391_corresponding_rule2_rule4_categories pins that silence for exactly this
*> operand pair: NV (PIC 9(2)V9) namesake NV (PIC N(3)) is not a corresponding pair and the receiver keeps
*> its prior content.
*> This program writes the SAME pair as an EXPLICIT MOVE, where 14.9.25.3 SR10 governs directly and table 16
*> prints "Numeric / Noninteger -> National, National-edited = No". A syntax rule is a "shall", so 4.2.2
*> paragraph 2 requires the compile-time mechanism: COBOL0819.
*> The two goldens together are the whole point of PB391 - ONE table, asked by two askers, answering the
*> same cell two ways because the two framings differ (selection vs. a written statement), never because the
*> two askers carry two tables. A regression that made CORRESPONDING start diagnosing, or made the written
*> MOVE stop, breaks exactly one of the pair.
*> Below 2002 the national operand is itself introduction-gated (COBOL0900), which is a different rule
*> and a different verdict, so this program is reject-at 2002 and later only.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB391MOVENVN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SRCNV PIC 9(2)V9 VALUE 3.5.
01 DSTNV PIC N(3) VALUE N"QQQ".
PROCEDURE DIVISION.
MAIN.
    MOVE SRCNV TO DSTNV.
    STOP RUN.
*>--- test
*> id: pb391_corresponding_rule2_sr8_binary
*> rules: [SR-14.9.25.3-13, GR-14.9.25.4-11]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB391 (second half). ISO 1989:2023 14.7.6 rule 2 - "In a MOVE statement, at least one of the
      *> data items is an elementary data item and the resulting move is valid according to the rules for the
      *> MOVE statement" - sends the CORRESPONDING pairing decision to the WHOLE of the MOVE statement's
      *> validity, not to 14.9.25.3 table 16 alone. 14.9.25.3 SR10, the rule that routes to the table, governs
      *> only "all other cases not described in Syntax rules 8 and 9", so SR8 is asked FIRST:
      *>
      *>   SR8 - "If identifier-1 references a data item described with usage binary-char, binary-short,
      *>          binary-long, or binary-double, identifier-2 shall reference a numeric or numeric-edited item."
      *>
      *> COBOL-2002 is SR8's introducing edition: the BINARY-CHAR / -SHORT / -LONG / -DOUBLE usages are a 2002
      *> addition to 13.18.60, so no COBOL-85 program can state this rule at all.
      *>
      *> The four namesake pairs read the rule directly. KX and KN have receivers that are neither numeric nor
      *> numeric-edited, so the pairs do NOT correspond and the receivers keep their prior content - a refused
      *> pair is a SILENT non-selection under rule 2, never a diagnostic. KD and KE have a numeric and a
      *> numeric-edited receiver, the two the rule names, so those pairs DO correspond and move. MM is the
      *> control proving the statement ran at all.
      *>
      *> Before PB391 the filter asked only table 16, where a BINARY-LONG item is an ordinary Numeric/Integer
      *> row member: KX paired and read 00000 over ZZZZZ, and KN paired and read the digits over its national
      *> receiver - while the SAME compiler refused the written MOVE of those very two items with COBOL0819
      *> (negative/pb391-move-binary-long-to-alphanumeric-written). One rule, two answers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB391CORRSR8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 KX USAGE BINARY-LONG VALUE 42.
          05 KN USAGE BINARY-LONG VALUE 42.
          05 KD USAGE BINARY-LONG VALUE 42.
          05 KE USAGE BINARY-LONG VALUE 42.
          05 MM PIC X(3) VALUE "AAA".
       01 G2.
          05 KX PIC X(5) VALUE "ZZZZZ".
          05 KN PIC N(5) VALUE N"QQQQQ".
          05 KD PIC 9(5) VALUE 11111.
          05 KE PIC ZZZZ9 VALUE "22222".
          05 MM PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY "KX2=[" KX OF G2 "]".
           DISPLAY "KN2=[" KN OF G2 "]".
           DISPLAY "KD2=[" KD OF G2 "]".
           DISPLAY "KE2=[" KE OF G2 "]".
           DISPLAY "MM2=[" MM OF G2 "]".
           GOBACK.
END PROGRAM PB391CORRSR8.
*>--- test
*> id: pb391_corresponding_rule2_sr9_varlen
*> rules: [SR-14.9.25.3-13, GR-14.9.25.4-11]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB391 (second half). ISO 1989:2023 14.7.6 rule 2 sends the CORRESPONDING pairing decision to
      *> the WHOLE of the MOVE statement's validity. 14.9.25.3 SR10, the rule that routes to table 16, governs
      *> only "all other cases not described in Syntax rules 8 and 9", so SR9 is asked before the table:
      *>
      *>   SR9 - "If identifier-1 or identifier-2 references a variable-length group then these groups shall be
      *>          compatible groups as specified in 8.5.1.12, Variable-length groups."
      *>
      *> 8.5.1.12.1 states the prohibition in terms of the OTHER operand - a variable-length group "may not
      *> undergo a comparison or a move operation, in either direction, explicitly or otherwise, unless the
      *> other operand is a compatible group" - so an ELEMENTARY namesake opposite a variable-length group is a
      *> violation, not a fall-through, in both directions.
      *>
      *> COBOL-2014 is SR9's introducing edition: a variable-length group needs a DYNAMIC LENGTH elementary
      *> item (13.18.19) or an OCCURS DYNAMIC table (13.18.38 format 4), both 2014 additions.
      *>
      *> VA (variable-length group -> elementary) and VB (elementary -> variable-length group) are the two
      *> directions 8.5.1.12.1 names, and they are the ONLY shapes in which SR9 can reach rule 2's filter at
      *> all: a group x group namesake pair DESCENDS instead (14.9.25.4 GR11 NOTE 5), so one side of any pair
      *> the filter sees is elementary and an engaged SR9 is therefore always a violation. Neither pair
      *> corresponds, so both receivers keep their prior content - a refused pair is a SILENT non-selection
      *> under rule 2, never a diagnostic. VC is the CONTROL for the descent: two compatible variable-length
      *> groups of the same name, whose elementary members DO pair and move, proving the fix refuses the pair
      *> SR9 names and not every namesake under a variable-length group. MM proves the statement ran.
      *>
      *> Before PB391 the filter asked only table 16, which has no row for a variable-length group and exempts
      *> every GROUP operand under 14.9.25.4 GR4: VA and VB both paired, and the emitted implied MOVE asked for
      *> a whole-group character image the pair can never have, so the program reached the RUN TIME and threw
      *> NotImplementedCobolFeatureException - while the SAME compiler refused the written MOVE of those two
      *> items with COBOL1931.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB391CORRSR9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 VA.
             10 VAD PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 VB PIC X(5) VALUE "SSSSS".
          05 VC.
             10 VCD PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 MM PIC X(3) VALUE "AAA".
       01 G2.
          05 VA PIC X(5) VALUE "ZZZZZ".
          05 VB.
             10 VBD PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 VC.
             10 VCD PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 MM PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN.
           MOVE "PP" TO VAD OF VA OF G1.
           MOVE "QQ" TO VCD OF VC OF G1.
           MOVE "RR" TO VBD OF VB OF G2.
           MOVE "TT" TO VCD OF VC OF G2.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY "VA2=[" VA OF G2 "]".
           DISPLAY "VB2=[" VBD OF VB OF G2 "]".
           DISPLAY "VC2=[" VCD OF VC OF G2 "]".
           DISPLAY "MM2=[" MM OF G2 "]".
           GOBACK.
END PROGRAM PB391CORRSR9.
*>--- test
*> id: pb427-same-type-below-2002
*> rules: [SR-14.9.25.3-2]
*> portable: unverified
*>---
*> The edition floor under pb427_same_type_by_position: 8.5.3.1's same-type rule has nothing to speak
*> about below COBOL-2002, because the TYPEDEF clause that declares a type and the TYPE clause that
*> references one are both 2002 introductions (ISO 1989:2023 13.18.58 / 13.18.57; Annex F.2).  The
*> minimal shape of the positive -- one STRONG type declaration and two items described with it -- is
*> therefore COBOL0900 at 85 and conforming from 2002 up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427BELOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEST-T IS TYPEDEF STRONG.
          05 OUTERG.
             10 INNERG.
                15 LEAFX PIC X(4).
       01 N1 TYPE NEST-T.
       01 N2 TYPE NEST-T.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "WXYZ" TO LEAFX OF N1
           MOVE OUTERG OF N1 TO INNERG OF N2
           DISPLAY "A=" LEAFX OF N2
           STOP RUN.
*>--- test
*> id: pb427-same-type-nonequivalent-declarations
*> rules: [SR-14.9.25.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.25.3 SR2: "If identifier-2 references a strongly-typed group item, identifier-1
*> shall be specified and be described as a group item of the same type."  8.5.3.1 defines "same type",
*> and its FIRST conjunct is only that the two type declarations "have the same type-name" -- they must
*> also have "the same presence or absence of the EXTERNAL clause and the STRONG phrase, and for each
*> elementary item in one type declaration there is a corresponding elementary item in the other type
*> declaration, starting at the same relative byte or bit position and having the same length in bytes
*> or bits".
*> Here the two source elements each declare SHAPE-T.  The names match; NOTHING else does -- one
*> elementary item of 6 bytes against two of 3.  They are NOT equivalent declarations, so OUTER-X and
*> INNER-Y are not of the same type and the MOVE is refused.
*> Before kb/Work PB427 the predicate compared the type NAME and stopped, so this program compiled and
*> RAN, depositing the alphabetic characters 'ABC' and 'DEF' into two PIC 9(3) numeric items -- exactly
*> the data-integrity breach 8.5.3.3's restrictions exist to prevent, and silently.
*> 85 is not listed: TYPEDEF STRONG is a 2002 introduction (13.18.58).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427NEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHAPE-T IS TYPEDEF STRONG.
          05 SA PIC X(6).
       01 OUTER-X TYPE SHAPE-T IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ABCDEF" TO SA OF OUTER-X
           CALL "PB427NEQIN" AS NESTED
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB427NEQIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHAPE-T IS TYPEDEF STRONG.
          05 SB PIC 9(3).
          05 SC PIC 9(3).
       01 INNER-Y TYPE SHAPE-T.
       PROCEDURE DIVISION.
       CMAIN.
           MOVE OUTER-X TO INNER-Y
           GOBACK.
       END PROGRAM PB427NEQIN.
       END PROGRAM PB427NEQ.
*>--- test
*> id: typedef_strong_ok
*> rules: [SR-14.9.25.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> STRONG TYPEDEF (data-model D17; ISO 13.18.58.2 / 8.5.3.3, COBOL-2002). Two records of the SAME strong type
      *> MOVE and COMPARE as whole records - 14.9.25.3 SR2 / 8.8.4.2.3 SR1 permit same-type whole-group operands;
      *> each field is still set individually. STRONG adds only compile-time checks, so the run output is identical
      *> to a hand-written group. A different-type MOVE/compare, a class condition on a strong group, and RENAMES/
      *> REDEFINES over a strong item are all rejected (COBOL1532/1533) - see TypedefStrongTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEDEF-STRONG-OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF STRONG.
          05 PX PIC 9(3).
          05 PY PIC 9(3).
       01 P1 TYPE POINT-T.
       01 P2 TYPE POINT-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 10 TO PX OF P1.
           MOVE 20 TO PY OF P1.
           MOVE P1 TO P2.
           DISPLAY "P2=[" PX OF P2 "][" PY OF P2 "]".
           IF P1 = P2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "UNEQUAL"
           END-IF.
           MOVE 99 TO PX OF P2.
           IF P1 = P2
               DISPLAY "EQUAL2"
           ELSE
               DISPLAY "UNEQUAL2"
           END-IF.
           GOBACK.
END PROGRAM TYPEDEF-STRONG-OK.
*>--- test
*> id: pb428-inline-invocation-no-returning
*> rules: [SR-14.9.25.3-3]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.4.1 makes an inline method invocation a REFERENCE to "a
      *> temporary data item returned from invocation of a method", and
      *> §2023:8.4.3.4.4 GR1b describes that temporary entirely in terms of "the
      *> RETURNING parameter in the specification of the method identified by
      *> literal-1".  §2023:14.8.3.1 states the same obligation from the other
      *> side: "A returning item is implicitly specified in the activating
      *> element when a function or inline method invocation is referenced."
      *> A method whose procedure division header declares no
      *> RETURNING item therefore has nothing for the identifier to reference
      *> — COBOL2139.  The INVOKE statement is the form for such a method,
      *> and the diagnostic says so.  kb/Work PB428.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB428N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB428N3C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB428N3C.
       01 W   PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB428N3C "NEW" RETURNING OBJ.
           MOVE OBJ :: "DOIT" TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB428N3.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB428N3C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. DOIT.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD DOIT.
       END OBJECT.
       END CLASS PB428N3C.
*>--- test
*> id: pb3605-initialize-replacing-numeric-by-space
*> rules: [SR-14.9.25.3-5]
*> portable: unverified
*>---
      *> kb/Work PB3605 - ISO 14.9.20.3 SR4 makes the implicit MOVE of INITIALIZE REPLACING ask the whole MOVE
      *> question: "a MOVE statement with identifier-2 or literal-1 as the sending item and an item of the
      *> specified category as the receiving operand shall be valid". MOVE SPACE TO <a numeric item> is valid at
      *> no edition (14.9.25.3 SR5; the 2002 text's own SR5 reads "The figurative constant SPACE shall not be
      *> moved to a numeric or numeric-edited item"), so REPLACING NUMERIC DATA BY SPACE is refused at 85, 2002,
      *> 2014 and 2023, naming SR5, and never as the 2023 removal COBOL0902.
      *>   cite.py --check 14.9.20.3 "For each of the other categories specified in the REPLACING phrase, a MOVE
      *>     statement with identifier-2 or literal-1 as the sending item" -> OK §2023:14.9.20.3 SR4
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3605I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9(3).
          05 A PIC X(3).
       PROCEDURE DIVISION.
           INITIALIZE G REPLACING NUMERIC DATA BY SPACE
           STOP RUN.
*>--- test
*> id: pb3605-move-space-numeric
*> rules: [SR-14.9.25.3-5]
*> portable: unverified
*>---
      *> kb/Work PB3605 - the move of the figurative constant SPACE to a numeric or numeric-edited item is
      *> prohibited at EVERY edition, not only at 2023:
      *>   cite.py --check 14.9.25.3 "In all other cases, the move of an alphanumeric figurative constant (SPACE,
      *>     QUOTE, HIGH-VALUE, LOW-VALUE, ALL "literal", or ALL symbolic-character) to either a numeric item or a
      *>     numeric-edited item is prohibited" -> OK §2023:14.9.25.3 SR5
      *> The 2002 text states the SPACE arm alone, as syntax rule 5 of its clause 14.8.24.2: "The figurative
      *> constant SPACE shall not be moved to a numeric or numeric-edited item" (the same sentence is in the 2009
      *> committee draft that led to 2014); VCR row 7.41 records the derived 1985 edge. So it is no 2023 removal
      *> (COBOL0902) and --permissive does not admit it: COBOL0819 names SR5 at 85, 2002, 2014 and 2023.
      *> The numeric receiver reports first; the numeric-edited one is refused the same way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3605N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE SPACE TO N
           MOVE SPACES TO E
           STOP RUN.
*>--- test
*> id: pb879-initialize-replacing-high-value-numeric-2023
*> rules: [SR-14.9.25.3-5]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.20.3 SR4: "For each of the other categories specified in the REPLACING phrase, a MOVE
*> statement with identifier-2 or literal-1 as the sending item and an item of the specified category as the
*> receiving operand shall be valid." At COBOL-2023 MOVE HIGH-VALUE TO <a numeric item> is not: 14.9.25.3 SR5
*> prohibits "the move of an alphanumeric figurative constant (SPACE, QUOTE, HIGH-VALUE, ...) to either a numeric
*> item or a numeric-edited item" (for HIGH-VALUE a removal - Annex E.2 item 1 - so it was permitted through
*> 2014; the positive twin is conformance-suite/cases/_unassigned/pb880_initialize_replacing_figurative_numeric).
*> kb/Work PB879: SR5's edition rows lived in VersionConformancePass.GateMove, reachable only from a bound
*> MOVE node INITIALIZE never builds, so this compiled clean at 2023 while the explicit MOVE was COBOL0902.
*> (This test wrote BY SPACE until kb/Work PB3605: SPACE into a numeric item is refused at EVERY edition, not
*> removed at 2023, so it is no witness of the edition row; pb3605-initialize-replacing-numeric-by-space is.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB879N23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 N PIC 9(3).
       PROCEDURE DIVISION.
           INITIALIZE G REPLACING NUMERIC DATA BY HIGH-VALUE
           DISPLAY "N=[" N "]"
           STOP RUN.
