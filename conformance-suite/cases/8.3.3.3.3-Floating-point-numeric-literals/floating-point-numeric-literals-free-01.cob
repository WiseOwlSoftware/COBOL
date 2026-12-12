*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb263_call_literal_arg_exact_value
*> rules: [GR-8.3.3.3.3-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB263 + PB264 — A NUMERIC LITERAL ARGUMENT CROSSES A CALL WITH ITS EXACT VALUE, in either
      *> notation and in either value-passing mode.
      *>
      *> ISO 8.3.3.3.2 rule 4: "The value of a fixed-point numeric literal is the algebraic quantity
      *> represented by the characters in the fixed-point numeric literal."
      *> ISO 8.3.3.3.3 rule 5: "The value of a floating-point numeric literal is the algebraic product of the
      *> value of its significand and the quantity derived by raising ten to the power of the exponent."
      *> So 1.2345678901234567890123E+3 and 1234.5678901234567890123 ARE THE SAME VALUE, and the four rows
      *> below (two notations x BY CONTENT / BY VALUE) shall all display it.
      *>
      *> ISO 14.2.3 GR9 gives the BY CONTENT argument its allocated record; GR10 gives BY VALUE one "of the
      *> same description as the formal parameter", filled as if by "a COMPUTE statement without the ROUNDED
      *> phrase". The formal PIC S9(5)V9(20) holds 4 integer and 19 fraction digits exactly, so no rule here
      *> rounds or truncates and every row's expected value is the literal itself.
      *>
      *> WHAT USED TO HAPPEN. The CALL argument lane rendered a literal through EmitText.UnscaledLit, whose
      *> contract is a scaled integer but which returned the source text as a binary64 double for the E-form:
      *> rows 2 and 4 were a RAW ROSLYN CS1503 ("cannot convert from 'double' to 'long'"), conforming source
      *> rejected with no COBOL diagnostic at all. Row 3 hard-wired a long cell and an unchecked (long) cast,
      *> so the 23-digit literal crossed as its MODULAR LOW-ORDER BITS (0.0000048071159228778590190), and the
      *> signed E-form of row 6 landed at the receiver-less working scale and lost its fraction after 6 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB263LX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-DUMMY PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
      *> The same value, written four ways.
           CALL "PB263CX" AS NESTED USING
               BY CONTENT 1234.5678901234567890123
           CALL "PB263CX" AS NESTED USING
               BY CONTENT 1.2345678901234567890123E+3
           CALL "PB263VX" AS NESTED USING
               BY VALUE 1234.5678901234567890123
           CALL "PB263VX" AS NESTED USING
               BY VALUE 1.2345678901234567890123E+3
      *> A narrow float literal (the long-carrier arm): 1.5E+3 is exactly 1500.
           CALL "PB263CX" AS NESTED USING BY CONTENT 1.5E+3
      *> A SIGNED float literal, both modes. Inside an arithmetic expression the leading sign is taken by the
      *> unary rule, so the BY VALUE spelling arrives negated rather than as one signed literal; both shall
      *> still deliver -0.00001234 exactly.
           CALL "PB263CX" AS NESTED USING BY CONTENT -1.234E-5
           CALL "PB263VX" AS NESTED USING BY VALUE -1.234E-5
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB263CX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC PIC S9(5)V9(20).
       PROCEDURE DIVISION USING LC.
       C1.
           DISPLAY "C=" LC
           GOBACK.
       END PROGRAM PB263CX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB263VX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC S9(5)V9(20).
       PROCEDURE DIVISION USING BY VALUE LV.
       V1.
           DISPLAY "V=" LV
           GOBACK.
       END PROGRAM PB263VX.
       END PROGRAM PB263LX.
*>--- test
*> id: pb263_invoke_literal_arg_exact_value
*> rules: [GR-8.3.3.3.3-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB263 — THE THIRD ARM of the same literal-rendering dispatch: INVOKE's numeric-literal
      *> argument path (OoEmitter), which renders through the same EmitText.UnscaledLit helper the two CALL
      *> arms use. PB264 recorded it as "not yet measured"; it was measured and it was broken the same way.
      *>
      *> ISO 8.3.3.3.3 rule 5 makes 1.2345678901234567890123E+3 exactly 1234.5678901234567890123, the same
      *> value as the fixed-point spelling below it, and ISO 14.2.3 GR9 fills a numeric BY CONTENT
      *> formal by "a COMPUTE statement without the ROUNDED phrase" — the formal
      *> PIC S9(5)V9(20) holds 4 integer and 19 fraction digits exactly, so nothing here rounds.
      *>
      *> WHAT USED TO HAPPEN: the E-form rows emitted a C# double into an Int128-typed store and the generated
      *> code did not compile — "error CS1503: cannot convert from 'double' to 'System.Int128'", a raw Roslyn
      *> failure on conforming source with no COBOL diagnostic. The fixed-point rows were already correct,
      *> which is why the two are pinned side by side here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB263IV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB263CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB263CL.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB263CL "NEW" RETURNING OBJ.
           INVOKE OBJ "TAKE" USING BY CONTENT 1234.5678901234567890123.
           INVOKE OBJ "TAKE" USING BY CONTENT 1.2345678901234567890123E+3.
           INVOKE OBJ "TAKE" USING BY CONTENT 1.5E+3.
           GOBACK.
       END PROGRAM PB263IV.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB263CL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC S9(5)V9(20).
       PROCEDURE DIVISION USING LK.
       T1.
           DISPLAY "I=" LK.
       END METHOD TAKE.
       END OBJECT.
       END CLASS PB263CL.
*>--- test
*> id: pb99_floating_literal_operand_exact
*> rules: [GR-8.3.3.3.3-5, GR-14.9.2.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB99 - a floating-point numeric literal in an OPERAND position keeps its EXACT value in every arithmetic
      *> mode (8.3.3.3.3 GR5: significand x 10^exponent): a MOVE source (14.9.25 - not native arithmetic, so the
      *> D16 binary64 latitude of 8.8.1.3 does not reach it), a relation or EVALUATE comparand (8.8.4.2 - algebraic
      *> values), a PERFORM VARYING FROM / BY value (14.9.28.2 admits only identifier / index-name / literal), a
      *> function argument. Before PB99 every one was a binary64: MOVE 1.2345678901234567890123E+3 stored
      *> 1234.56789012345685803008, the same literal into a floating-point numeric-edited item lost D21's exact
      *> channel, and FROM 1.0E+3 set a 20-decimal item to 999.99999999999999916 (the binary64 1E+23).
      *> ⛔ SINCE OWNER DECISION D-B (kb/Work PB156, 2026-08-30) ARITHMETIC STATEMENTS AND EXPRESSIONS ARE EXACT
      *> TOO - 14.9.2.4 GR4 excludes only operands "described with usage" binary-*/float-*, never a literal, so
      *> there is now ONE literal rendering for every position (NumericRenderer.LiteralNum).  The arithmetic leg
      *> below is extended with the digits that prove it: ADD 1.5E+3 was exact here anyway, so W20 carries a
      *> literal binary64 cannot hold.  pb156_float_literal_exact_native is the whole-family pin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB99OX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(5)V9(20).
       01 E1 PIC 9.9(25)E+99.
       01 F1 USAGE FLOAT-LONG.
       01 I1 PIC 9(4).
       01 NE PIC ZZ9.99.
       01 W20 PIC 9(20) VALUE 12345678901234567890.
       PROCEDURE DIVISION.
           MOVE 1.2345678901234567890123E+3 TO N1
           DISPLAY "MOVE N1=" N1.
           MOVE 1.2345678901234567890123E+3 TO E1
           DISPLAY "MOVE E1=" E1.
           MOVE 1.5E+3 TO F1 I1 NE
           DISPLAY "F1=" F1 " I1=" I1 " NE=" NE.
           IF 1.2345678901234567890123E+3 = 1234.5678901234567890123 DISPLAY "relation exact" END-IF
           IF F1 = 1.5E+3 DISPLAY "float relation" END-IF
           IF 1.5E+3 > I1 - 1 DISPLAY "mixed relation" END-IF
           EVALUATE I1
              WHEN 1.5E+3 DISPLAY "EVALUATE"
              WHEN OTHER DISPLAY "EVALUATE FAIL"
           END-EVALUATE
           PERFORM VARYING N1 FROM 1.0E+3 BY 5.0E-1 UNTIL N1 > 1001
              DISPLAY "VARYING N1=" N1
           END-PERFORM
           DISPLAY "ABS=" FUNCTION ABS(-1.5E+3) " SQRT=" FUNCTION SQRT(2.25E+0) " MAX=" FUNCTION MAX(1.5E+3 2000).
           ADD 1.5E+3 TO I1
           DISPLAY "ADD I1=" I1.
           ADD 1.0E+0 TO W20
           DISPLAY "ADD W20=" W20.
           GOBACK.
END PROGRAM PB99OX.
*>--- test
*> id: pb97_value_literal_form_and_88_edited
*> rules: [GR-8.3.3.3.3-5, SR-13.18.63.3-3, SR-13.18.63.3-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB97 - the numeric VALUE literal's FORM and the numeric-edited condition-name. (1) A floating-point
      *> literal is a numeric literal (8.3.3.3.3) whose value is significand x 10^exponent (GR5): on a
      *> fixed-point numeric subject it is legal when that value is representable exactly (13.18.63.3 SR2) - it
      *> used to crash the backend (CS0595). (2) A numeric-edited item's numeric VALUE literals convert "according
      *> to the rules for the MOVE statement" in formats 1, 2 AND 4 (13.18.63.3 SR6), so a level-88 on a
      *> numeric-edited conditional variable compares the EDITED image (8.8.4.5 GR2 - the relation-condition
      *> rules) - the raw text "10" was compared to " 10.00" and every such condition-name was silently false.
      *> (3) The floating-point numeric-edited item's VALUE (D21/PB66): a floating-point literal, ZERO, or the
      *> integer / decimal literal zero, each edited as MOVE would.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB97VL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NU1 PIC 9(5)V99 VALUE 1.5E+3.
       01 NU2 PIC S9(5)V99 VALUE -1.5E+3.
       01 NU3 PIC 9(5)V99 VALUE 0.0E+0.
       01 NU4 PIC 9V9(8) VALUE 1.234E-5.
       01 NU5 PIC 9(3) VALUE 12.5E+1.
       01 NU6 COMP-5 PIC S9(4) VALUE 1.5E+3.
       01 NE PIC ZZ9.99.
          88 NE-IS-TEN VALUE 10.
          88 NE-IS-ZERO VALUE ZERO.
          88 NE-SMALL VALUE 1 THRU 5.
          88 NE-LITERAL VALUE " 10.00".
       01 FE PIC +9.9(3)E+99.
          88 FE-IS-BIG VALUE 1.5E+3.
          88 FE-IS-ZERO VALUE ZERO.
          88 FE-RANGE VALUE 1.0E+2 THRU 2.0E+2.
       01 NU PIC 9(5)V99.
          88 NU-IS-BIG VALUE 1.5E+3.
       01 F5 PIC +9.9(3)E+99 VALUE 1.5E+3.
       01 F6 PIC +9.9(3)E+99 VALUE ZERO.
       01 F7 PIC -9.9(3)E+99 VALUE 0.
       01 F8 PIC -9.9(3)E+99 VALUE 0.00.
       01 F9 PIC 9.9(3)E+99 BLANK WHEN ZERO VALUE ZERO.
       PROCEDURE DIVISION.
           DISPLAY "NU1=" NU1 " NU2=" NU2 " NU3=" NU3 " NU4=" NU4 " NU5=" NU5 " NU6=" NU6.
           MOVE 10 TO NE
           IF NE-IS-TEN DISPLAY "NE-IS-TEN true [" NE "]" END-IF
           IF NE-LITERAL DISPLAY "NE-LITERAL true" END-IF
           IF NOT NE-IS-ZERO DISPLAY "NE-IS-ZERO false" END-IF
           MOVE 0 TO NE
           IF NE-IS-ZERO DISPLAY "NE-IS-ZERO true [" NE "]" END-IF
           MOVE 3 TO NE
           IF NE-SMALL DISPLAY "NE-SMALL true [" NE "]" END-IF
           MOVE 6 TO NE
           IF NOT NE-SMALL DISPLAY "NE-SMALL false [" NE "]" END-IF
           MOVE 1500 TO FE
           IF FE-IS-BIG DISPLAY "FE-IS-BIG true [" FE "]" END-IF
           MOVE 0 TO FE
           IF FE-IS-ZERO DISPLAY "FE-IS-ZERO true [" FE "]" END-IF
           MOVE 150 TO FE
           IF FE-RANGE DISPLAY "FE-RANGE true [" FE "]" END-IF
           MOVE 1500 TO NU
           IF NU-IS-BIG DISPLAY "NU-IS-BIG true" END-IF
           DISPLAY "F5=[" F5 "] F6=[" F6 "] F7=[" F7 "] F8=[" F8 "] F9=[" F9 "]".
           GOBACK.
END PROGRAM PB97VL.
*>--- test
*> id: pb674-floating-point-literal-85
*> rules: [SR-8.3.3.3.3-1]
*> portable: unverified
*>---
      *> kb/Work PB674 - the floating-point numeric literal (8.3.3.3.3 1), "formed from two fixed-point numeric
      *> literals separated by the letter 'E' without intervening spaces") is a COBOL-2002 introduction (VCR row 7.37,
      *> derived): COBOL-85's numeric literal is the fixed-point form alone. This program declares no floating-point
      *> data item, so nothing but the literal can draw the diagnostic: at --std 85 each of the two literals
      *> below (one in a VALUE clause, one as a MOVE source) draws COBOL0900. The
      *> accepted twin is pb674_floating_point_literal_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB674FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(5)V99 VALUE 1.5E2.
       01 B PIC 9(5)V99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 2.5E1 TO B
           STOP RUN.
*>--- test
*> id: pb674_floating_point_literal_2002
*> rules: [SR-8.3.3.3.3-1, GR-8.3.3.3.3-5]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB674 - the FLOATING-POINT NUMERIC LITERAL, 8.3.3.3.3 1): "A floating-point numeric literal is formed
      *> from two fixed-point numeric literals separated by the letter 'E' without intervening spaces", and 5): its
      *> value "is the algebraic product of the value of its significand and the quantity derived by raising ten to
      *> the power of the exponent". COBOL-85's numeric literal is the fixed-point form alone, so the form is a
      *> COBOL-2002 introduction (VCR row 7.37, derived): this program, which declares NO floating-point data item,
      *> compiles at 2002 and later and is refused at 85 (negative/pb674-floating-point-literal-85).
      *> The literal is written in every position class a numeric literal has, and each position must keep the
      *> value rule 5 gives, so a position the gate failed to reach would still compile at 85 and a position the
      *> evaluator failed to reach would print another number:
      *>   VALUE            1.5E2   = 1.5 x 10^2    = 150      -> A  = 150.00
      *>   MOVE source      2.5E1   = 2.5 x 10^1    = 25       -> B  = 25.00
      *>   COMPUTE operand  2.5E-1  = 2.5 x 10^-1   = 0.25     -> B  = A + 0.25 = 150.25
      *>   ADD operand      1.0E1   = 1.0 x 10^1    = 10       -> B  = 160.25
      *>   relation operand 1.6E2   = 1.6 x 10^2    = 160      -> B > 160 is true
      *>   function argument 1.25E2 = 1.25 x 10^2   = 125      -> C  = INTEGER (125) = 125
      *> Each leg can fail on its own: a wrong exponent sign prints 160.25 as 0.00 or 1600.25, and a literal read as
      *> its significand alone prints 1.50 for A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB674FP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(5)V99 VALUE 1.5E2.
       01 B PIC 9(5)V99.
       01 C PIC 9(3).
       01 ED PIC ZZZZ9.99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE A TO ED
           DISPLAY "VALUE " ED
           MOVE 2.5E1 TO B
           MOVE B TO ED
           DISPLAY "MOVE " ED
           COMPUTE B = A + 2.5E-1
           MOVE B TO ED
           DISPLAY "COMPUTE " ED
           ADD 1.0E1 TO B
           MOVE B TO ED
           DISPLAY "ADD " ED
           IF B > 1.6E2
               DISPLAY "RELATION TRUE"
           ELSE
               DISPLAY "RELATION FALSE"
           END-IF
           COMPUTE C = FUNCTION INTEGER (1.25E2)
           DISPLAY "FUNCTION " C
           GOBACK.
END PROGRAM PB674FP.
*>--- test
*> id: pb66_float_edited_comma_mode
*> rules: [SR-8.3.3.3.3-1, SR-13.18.40.3-13, GR-14.6.8.4-1, GR-14.6.8.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB66 / PB98 - DECIMAL-POINT IS COMMA (12.3.7.4 GR14 a) exchanges the functions of the comma and the period in
      *> PICTURE character-strings (13.18.40.3) AND in numeric literals - the floating-point literal's significand
      *> included (8.3.3.3.3: "two fixed-point numeric literals separated by the letter E"), so `1,5E+3` is ONE
      *> literal of value 1500 (PB98: it was a parse error in the procedure division and silently seeded 1 in a
      *> VALUE clause). A floating-point numeric-edited picture written -9,9(5)E+99 has its decimal point at the
      *> comma; 9.999E+99 has the period as a simple-insertion (grouping) character and a four-digit integer
      *> significand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB66FC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC -9,9(5)E+99.
       01 E2 PIC +9(3),9(2)E+999 VALUE 1,5E+3.
       01 E3 PIC 9.999E+99.
       01 N1 PIC S9(5)V9(3) VALUE -12345,678.
       01 N2 PIC S9(5)V9(3).
       01 F1 USAGE FLOAT-LONG VALUE 1,5E+3.
       01 F2 USAGE FLOAT-LONG.
       01 U1 PIC 9(5)V99 VALUE 1,5E+3.
       PROCEDURE DIVISION.
           DISPLAY "E2 VALUE [" E2 "]".
           MOVE N1 TO E1
           DISPLAY "N1->E1   [" E1 "]".
           MOVE E1 TO N2
           DISPLAY "E1->N2   [" N2 "]".
           MOVE 1234,5 TO E3
           DISPLAY "->E3     [" E3 "]".
           DISPLAY "F1=" F1 " U1=" U1.
           MOVE 2,5E+2 TO F2
           DISPLAY "F2=" F2.
           MOVE -1,5E-1 TO N2
           DISPLAY "N2=" N2.
           COMPUTE N2 = 1,25E+2 + 0,75E+2
           DISPLAY "N2=" N2.
           IF FUNCTION ABS(-2,5E+1) = 25 DISPLAY "FUNCTION ARG OK" END-IF
           GOBACK.
END PROGRAM PB66FC.
*>--- test
*> id: pb99_floating_literal_extremes
*> rules: [SR-8.3.3.3.3-1, SR-8.3.3.3.3-2, SR-8.3.3.3.3-3, GR-8.3.3.3.3-5, DOC-A.1-82]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB99 - the floating-point numeric literal at its LEGAL extremes: a 36-digit significand and a four-digit
      *> exponent (8.3.3.3.3 SR2/SR3) seeding a floating-point numeric-edited item keep the EXACT value (the VALUE
      *> path composes the edited image from the literal's significand and power of ten - no binary64 on the way,
      *> so 1.0E+9999 lands in PIC 9E+9999); a literal at binary64's / binary32's edge seeds a FLOAT-LONG /
      *> FLOAT-SHORT item and evaluates in a statement (the implementor-defined exponent range, CONFORMANCE.md 7
      *> item 82); a fixed-point numeric item takes a floating-point literal at its exact value (13.18.63.3 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB99FX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC 9.9(35)E+9999 VALUE 1.23456789012345678901234567890123456E+9999.
       01 E2 PIC 9E+9999 VALUE 1.0E+9999.
       01 E3 PIC -9.9(3)E+9999 VALUE -5.0E-9999.
       01 F1 USAGE FLOAT-LONG VALUE 1.7E+308.
       01 F2 USAGE FLOAT-SHORT VALUE 3.0E+38.
       01 F3 USAGE FLOAT-LONG.
       01 N1 PIC 9(5)V9(3) VALUE 1.5E+3.
       01 N2 PIC 9V9(9) VALUE 5.0E-9.
       PROCEDURE DIVISION.
           DISPLAY "E1=[" E1 "]".
           DISPLAY "E2=[" E2 "] E3=[" E3 "]".
           MOVE 1.0E-300 TO F3
           IF F3 < 1.0E-299 AND F1 > 1.0E+308 DISPLAY "F1/F3 in range" END-IF
           IF F2 > 2.0E+38 DISPLAY "F2 in range" END-IF
           DISPLAY "N1=" N1 " N2=" N2.
           GOBACK.
END PROGRAM PB99FX.
*>--- test
*> id: pb99-floating-literal-form
*> rules: [SR-8.3.3.3.3-2, SR-8.3.3.3.3-3, SR-8.3.3.3.3-4]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.3.3.3.3 SR2 (the significand shall be from 1 to 36 digits), SR3 (the exponent shall have a
      *> maximum of four digits), SR4 (a zero significand requires a zero exponent and no negative sign in either
      *> part): each entry below violates one rule and is COBOL1661 (kb/Work PB99 - the five-digit exponent used to
      *> reach Roslyn as an overflowing C# double literal, CS0594; the others compiled silently). The form is checked
      *> at the ONE numeric-literal normalizer, so the VALUE clause, a level-88 and a statement all report it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB99NF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-LONG VALUE 1.234567890123456789012345678901234567890E+2.
       01 F2 USAGE FLOAT-LONG VALUE 1.0E12345.
       01 F3 USAGE FLOAT-LONG VALUE 0.0E+5.
       01 F4 USAGE FLOAT-LONG VALUE -0.0E+0.
       01 F5 USAGE FLOAT-LONG VALUE 0.0E-0.
       01 F6 USAGE FLOAT-LONG.
          88 F6-BIG VALUE 1.0E12345.
       PROCEDURE DIVISION.
           MOVE 0.0E+3 TO F6
           COMPUTE F6 = 1.0E00001 + 1
           STOP RUN.
*>--- test
*> id: pb6467-floating-literal-exponent-past-int
*> rules: [SR-8.3.3.3.3-3]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.3.3.3.3 SR3: the exponent "shall have a maximum of four digits" (three at COBOL-2002,
      *> 2002:8.3.1.2.2.2 item 3). Each VALUE below carries an exponent far past that limit, eleven or ten digits,
      *> and each is COBOL1661, the one verdict. The legs fail when the binder goes on to read the refused literal:
      *> a fixed-point subject (X, Z) has its floating-point VALUE rewritten to the exact fixed-point value
      *> (8.3.3.3.3 GR5), and a floating-point numeric-edited subject (Y) and a level-88 (X-BIG) have the
      *> literal's digit span measured against the PICTURE (13.18.63.3 SR2, SR6). An eleven-digit exponent
      *> passes the int range and threw OverflowException from the expansion and the measure, an internal
      *> compiler error; the ten-digit one asked the expansion for two thousand million zeros (kb/Work PB6467).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6467XP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(5) VALUE 1.5E99999999999.
          88 X-BIG VALUE 2.5E99999999999.
       01 Y PIC +9.99E+99 VALUE 1.5E99999999999.
       01 Z PIC 9(5) VALUE 1.5E2000000000.
       PROCEDURE DIVISION.
           DISPLAY X Y Z
           STOP RUN.
*>--- test
*> id: pb99-floating-literal-range-statement
*> rules: [SR-8.3.3.3.3-3]
*> portable: unverified
*>---
      *> THE STATEMENT LANE of 8.3.3.3.3 r3's implementor-defined exponent range, on its own (kb/Work PB276).
      *>
      *> r3: "The maximum permitted value and minimum permitted value of the exponent is implementor-defined".
      *> For a literal in a STATEMENT the literal is its exact 8.3.3.3.3 rule-5 value carried on the SDIDI in
      *> every arithmetic mode, so WiseOwl COBOL's determination (CONFORMANCE.md 7, A.1 item 82) is the decimal128
      *> range, about 1E-6176 to 9.99E+6144.  1.0E+9999 and 1.0E-9999 are past it - and are the widest a legal
      *> literal can be, since SR3 caps the exponent at four digits.  1.0E+400 is INSIDE that range and compiles
      *> (pb156_float_literal_exact_native pins it); before owner decision D-B it was a hard COBOL1661 under
      *> native arithmetic and legal under STANDARD-DECIMAL.
      *>
      *> ⛔ WHY THIS IS A SEPARATE FIXTURE. The harness asserts only that SOME diagnostic of the compilation
      *> contains COBOL1661.  While these three statements shared a file with the VALUE-clause entries F1-F4,
      *> those entries alone satisfied that assertion and the statement lane was never independently witnessed -
      *> a green negative that would have stayed green if CheckLiteral's screen were deleted outright.  The
      *> VALUE-clause half is pb99-floating-literal-range.cob; nothing in THIS file has a VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB99NRS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F4 USAGE FLOAT-LONG.
       01 N1 PIC 9(5)V99.
       PROCEDURE DIVISION.
           MOVE 1.0E+9999 TO F4
           COMPUTE N1 = 1.0E-9999 * 2
           IF F4 > 1.0E+9999 DISPLAY "X" END-IF
           STOP RUN.
*>--- test
*> id: pb99-floating-literal-range
*> rules: [SR-8.3.3.3.3-3, DOC-A.1-82]
*> portable: unverified
*>---
      *> ISO 1989:2023 8.3.3.3.3 r3: "The maximum permitted value and minimum permitted value of the exponent is
      *> implementor-defined".  TWO different rules live here and they answer to two different carriers - the split
      *> is owner decision D-B (kb/Work PB156 + PB195, 2026-08-30):
      *>
      *>   (a) A VALUE clause on a FLOATING-POINT item - 13.18.63.3 SR2 wants "permissible values within the
      *>       range indicated by the PICTURE clause or the USAGE clause", and a FLOAT-* subject has no
      *>       PICTURE, so the range is that ITEM's carrier: binary32 for FLOAT-SHORT / FLOAT-BINARY-32,
      *>       binary64 for FLOAT-LONG / FLOAT-BINARY-64.  F1-F4 below.
      *>
      *>   (b) A literal in a STATEMENT - the decimal128 range, about 1E-6176 to 9.99E+6144.  That lane has its
      *>       OWN fixture, pb99-floating-literal-range-statement.cob, and this one has no PROCEDURE-DIVISION
      *>       literal at all (kb/Work PB276).  ⛔ THE HARNESS ASSERTS ONLY THAT SOME DIAGNOSTIC CONTAINS
      *>       COBOL1661: while both lanes shared a file, F1-F4 alone satisfied that assertion and the
      *>       statement screen was never witnessed - deleting it outright would have left this negative green.
      *>
      *> Every entry here is COBOL1661 (kb/Work PB99 - before it Roslyn reported CS0594 on the generated C#
      *> double literal, no COBOL diagnostic).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB99NR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-LONG VALUE 1.0E+400.
       01 F2 USAGE FLOAT-SHORT VALUE 1.0E+39.
       01 F3 USAGE FLOAT-LONG VALUE 1.0E-400.
       01 F4 USAGE FLOAT-LONG.
          88 F4-HUGE VALUE 1.0E+400.
       PROCEDURE DIVISION.
           STOP RUN.
