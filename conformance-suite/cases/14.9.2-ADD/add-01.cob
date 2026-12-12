      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb2144-add-to-literal-rounded
      *> rules: [FMT-14.9.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> ADD Format 2's TO operand is a sending operand and takes no rounded-phrase; only the GIVING
      *> receivers do. Before the fix ROUNDED after a literal was a parse error (COBOL2269).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           ADD A TO 2 ROUNDED GIVING C
           STOP RUN.
      *>--- test
      *> id: pb2144-add-to-receiver-then-literal
      *> rules: [FMT-14.9.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> ADD Format 1 prints `TO {identifier-2 [rounded-phrase]} ...`: receivers only, so the literal 3
      *> is refused by name. Before the fix it was a parse error (COBOL2269); MULTIPLY's twin was named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           ADD A TO B 3
           STOP RUN.
      *>--- test
      *> id: pb2144-add-to-two-giving
      *> rules: [FMT-14.9.2.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> ADD Format 2 prints ONE `TO {identifier-2 | literal-2}`; two TO operands are a format violation.
      *> Before the fix this was a parse error (COBOL2269) where MULTIPLY's twin drew COBOL1689.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           ADD A TO 2 3 GIVING C
           STOP RUN.
      *>--- test
      *> id: pb5203-add-giving-one-operand
      *> rules: [FMT-14.9.2.2]
      *>---
      *> ISO 14.9.2.2 Format 2 (and 1985 VI.6.6.2 Format 2) prints a
      *> second addend, {identifier-2 | literal-2}, after the optional
      *> word TO and before GIVING; the braces make it required
      *> (5.2.6.3 "shall be explicitly specified"). ADD A GIVING D
      *> writes one addend and is no ADD format. It compiled at every
      *> edition and stored A in D (kb/Work PB5203); it is refused
      *> with COBOL1689 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5203N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 5.
       01 D PIC 9(3) VALUE 0.
       01 T PIC X(3).
       PROCEDURE DIVISION.
       P1.
           ADD A GIVING D.
           MOVE D TO T.
           DISPLAY T.
           STOP RUN.
      *>--- test
      *> id: pb5203_add_giving_two_addends
      *> rules: [FMT-14.9.2.2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO 14.9.2.2 Format 2 (and 1985 VI.6.6.2 Format 2) prints
      *> ADD {identifier-1 | literal-1} ... TO {identifier-2 |
      *> literal-2} GIVING, where only the word TO is optional: the
      *> braces make identifier-2 or literal-2 required (14.9.2.2;
      *> 5.2.6.3 "shall be explicitly specified"). So TO may be left
      *> out and the last operand before GIVING is then identifier-2.
      *> Each leg fails if an addend is dropped: A B GIVING D stores
      *> 5 + 7 = 12 (a lost B stores 5); A 1 TO B GIVING D stores
      *> 5 + 1 + 7 = 13; the literal leg 2 TO 3 GIVING D stores 5.
      *> The refused one-addend form is pb5203-add-giving-one-operand.
      *> Each sum is moved to an alphanumeric item to be displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5203A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 5.
       01 B PIC 9(3) VALUE 7.
       01 D PIC 9(3) VALUE 0.
       01 T PIC X(3).
       PROCEDURE DIVISION.
       P1.
           ADD A B GIVING D.
           MOVE D TO T.
           DISPLAY T.
           ADD A 1 TO B GIVING D.
           MOVE D TO T.
           DISPLAY T.
           ADD 2 TO 3 GIVING D.
           MOVE D TO T.
           DISPLAY T.
           EXIT PROGRAM.
       END PROGRAM PB5203A.
      *>--- test
      *> id: pb228_add_standard_decimal
      *> rules: [GR-14.9.2.4-1, GR-14.9.2.4-2, GR-14.9.2.4-3]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.2.4 GR1, GR2 and GR3, SECOND PARAGRAPH of each -
      *> the ADD rules that exist only under standard arithmetic.
      *> GR1: "the result of the initial evaluation is equivalent to
      *> the result of the arithmetic expression (operand-11 +
      *> operand-12 + ... + operand-1n)" in the order written, and the
      *> receiver's sum is "(initial-evaluation + identifier-2)".
      *> GR2: "(operand-11 + operand-12 + ... + operand-1n +
      *> operand-2)", operand-2 being the TO operand: it comes LAST.
      *> GR3: per pair "(operand-1 + operand-2)", operand-1 from
      *> identifier-4, operand-2 the corresponding identifier-5 item.
      *> STANDARD-BINARY, the rules' other named mode, is a declared
      *> non-support (docs/CONFORMANCE.md A.3) and is not exercised.
      *>
      *> WHY THE ORDER IS VISIBLE HERE AND NOWHERE ELSE. Native
      *> addition is exact, so it is commutative and associative; an
      *> SDIDI is decimal128 (§2023:8.8.1.5.2: "a maximum precision of 34
      *> decimal digits"), each addition is a correctly rounded
      *> formatOf-addition (§2023:8.8.1.5.3), and with no INTERMEDIATE
      *> ROUNDING clause NEAREST-AWAY-FROM-ZERO is implied (§2023:11.9.11.2
      *> GR3a). With X = 10**30 (31 digits) and Z = 0.0004, X + Z
      *> needs 35 digits and rounds to X: the 0.0004 is lost, so WHICH
      *> operands are added first decides the answer. Y = -(10**30).
      *> Unparenthesized + runs left to right (§2023:8.8.1.2 GR3). Every
      *> store truncates (§2023:14.7.4.3 GR2: no ROUNDED = TRUNCATION).
      *> The composite-of-operands cap of 31 digits is a NATIVE rule
      *> (§2023:14.7.7 SR2), so these 35-digit composites are legal only
      *> because standard-decimal arithmetic is in effect.
      *>
      *> TO-1  ADD X Z Y TO R1 (R1 = 0): initial evaluation
      *>       (X + Z) + Y = X + Y = 0, then 0 + R1 = 0.0000.
      *>       Native exact arithmetic would give 0.0004.
      *> TO-2  ADD X Y Z TO R2 (R2 = 0.0004): initial evaluation
      *>       (X + Y) + Z = 0.0004, then 0.0004 + R2 = 0.0008.
      *>       Folding the RECEIVER in first, ((R2 + X) + Y) + Z,
      *>       loses R2 to the 34-digit rounding: 0.0004.
      *> GIV-1 ADD X Z Y GIVING G1: (X + Z) + Y = 0.0000.
      *> GIV-2 ADD X Y Z GIVING G2: (X + Y) + Z = 0.0004; with GIV-1
      *>       this pins "in the order in which they are specified".
      *> GIV-3 ADD X Z TO Y GIVING G3: operand-2 (Y) LAST,
      *>       (X + Z) + Y = 0.0000; taking it first, (Y + X) + Z,
      *>       would give 0.0004.
      *> CORR  ADD CORRESPONDING SRC TO DST: the pair P is
      *>       0.9996 + (10**30 + 4) = 10**30 + 4.9996, 35 digits,
      *>       rounded to 34 at the thousandths -> 10**30 + 5.000, and
      *>       truncated into PIC 9(31): ...0005. Native exact
      *>       arithmetic would truncate 10**30 + 4.9996 to ...0004.
      *>       The pair Q (0.55 + 2.2 = 2.75 -> PIC 9V9 2.7) is exact
      *>       in both modes; SRC's S has no DST partner and DST's T
      *>       none in SRC, so T keeps 9 (§2023:14.7.6 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB228ASD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X  PIC S9(31) VALUE  1000000000000000000000000000000.
       01 Y  PIC S9(31) VALUE -1000000000000000000000000000000.
       01 Z  PIC SV9(4) VALUE 0.0004.
       01 R1 PIC 9V9(4) VALUE 0.
       01 R2 PIC 9V9(4) VALUE 0.0004.
       01 G1 PIC 9V9(4).
       01 G2 PIC 9V9(4).
       01 G3 PIC 9V9(4).
       01 ED PIC 9.9999.
       01 SRC.
          05 P PIC V9(4) VALUE 0.9996.
          05 Q PIC V99 VALUE 0.55.
          05 S PIC 9 VALUE 7.
       01 DST.
          05 P PIC 9(31) VALUE 1000000000000000000000000000004.
          05 Q PIC 9V9 VALUE 2.2.
          05 T PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN.
           ADD X Z Y TO R1
           MOVE R1 TO ED
           DISPLAY "TO-1  R1=" ED
           ADD X Y Z TO R2
           MOVE R2 TO ED
           DISPLAY "TO-2  R2=" ED
           ADD X Z Y GIVING G1
           MOVE G1 TO ED
           DISPLAY "GIV-1 G1=" ED
           ADD X Y Z GIVING G2
           MOVE G2 TO ED
           DISPLAY "GIV-2 G2=" ED
           ADD X Z TO Y GIVING G3
           MOVE G3 TO ED
           DISPLAY "GIV-3 G3=" ED
           ADD CORRESPONDING SRC TO DST
           DISPLAY "CORR  P=" P OF DST
           DISPLAY "CORR  Q=" Q OF DST " T=" T
           GOBACK.
       END PROGRAM PB228ASD.
      *>--- test
      *> id: pb228_add_corresponding_values
      *> rules: [GR-14.9.2.4-3]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.2.4 GR3 and GR5 - ADD CORRESPONDING under native
      *> arithmetic, at COBOL-2002. GR3: "data items in identifier-4
      *> are added to and stored in corresponding items in
      *> identifier-5"; GR5: the pairs are chosen by §2023:14.7.6 and "The
      *> results are the same as if the user had referred to each
      *> pair of corresponding identifiers in separate ADD
      *> statements". The rule has no edition delta; the xunit
      *> AddCorresponding cases run at 85 and 2014/
      *> corresponding_rounded_mode at 2014, so this golden is the
      *> value evidence at 2002 (kb/Work PB228).
      *>
      *> A    12 + 100 = 112 into PIC 999.
      *> B    1.25 + 2.1 = 3.35; no ROUNDED phrase means TRUNCATION
      *>      (§2023:14.7.4.3 GR2), so PIC 9V9 holds 3.3 and DISPLAYs 33.
      *> C    -5 + 3 = -2; SIGN IS LEADING SEPARATE shows -02.
      *> K    a pair one level down: GRP OF SRC and GRP OF DST give
      *>      K the same qualifiers up to SRC and DST (§2023:14.7.6
      *>      rule 1), so 2 + 40 = 42.
      *> N    SRC's N is alphanumeric, and an ADD pair needs both
      *>      items numeric (§2023:14.7.6 GR3): no pair, N keeps 4.
      *> T    DST's T has no partner in SRC (rule 1): T keeps 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB228ACN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 A PIC 99 VALUE 12.
          05 B PIC 9V99 VALUE 1.25.
          05 C PIC S99 VALUE -5.
          05 GRP.
             10 K PIC 9 VALUE 2.
          05 N PIC X VALUE "Z".
          05 S PIC 9 VALUE 7.
       01 DST.
          05 A PIC 999 VALUE 100.
          05 B PIC 9V9 VALUE 2.1.
          05 C PIC S99 SIGN IS LEADING SEPARATE VALUE 3.
          05 GRP.
             10 K PIC 99 VALUE 40.
          05 N PIC 9 VALUE 4.
          05 T PIC 9 VALUE 9.
       01  A-E1 PIC ZZ9.
       01  B-E1 PIC Z9.9.
       01  C-E1 PIC +99.
       01  K-E1 PIC Z9.
       01  N-E1 PIC X.
       01  T-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           ADD CORRESPONDING SRC TO DST
           MOVE A OF DST TO A-E1
           MOVE B OF DST TO B-E1
           MOVE C OF DST TO C-E1
           DISPLAY "A=" A-E1 " B=" B-E1 " C=" C-E1
           MOVE K OF DST TO K-E1
           MOVE N OF DST TO N-E1
           MOVE T TO T-E
           DISPLAY "K=" K-E1 " N=" N-E1 " T=" T-E
           EXIT PROGRAM.
       END PROGRAM PB228ACN.
      *>--- test
      *> id: pb229_corresponding_size_error_per_pair
      *> rules: [GR-14.9.2.4-5, GR-14.9.44.4-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB229 - every implied statement of ADD / SUBTRACT
      *>   CORRESPONDING is a separate statement, so a size error in
      *>   one pair never stops the next, and the statement-level
      *>   outcome is taken after all of them.
      *> cite.py --check 14.9.2.4 "The results are the same as if the
      *>   user had referred to each pair of corresponding identifiers
      *>   in separate ADD statements" -> OK 14.9.2.4 5)
      *> cite.py --check 14.7.6 "the imperative-statement in the SIZE
      *>   ERROR phrase is executed after all of the implied statements
      *>   are completed" -> OK 14.7.6
      *> cite.py --check 14.7.6 "the level-3 EC-SIZE exception
      *>   condition for the last of the implied statements that raised
      *>   a size error condition is set to exist after all of the
      *>   implied statements are completed" -> OK 14.7.6
      *> Two kinds of size error, one per pair kind:
      *>   A  FLOAT-LONG 1E308 + 1E308 is past the binary64 range of
      *>      the intermediate: it is raised while the SUM is evaluated
      *>      (EC-SIZE-OVERFLOW, 14.7.5 no-phrase rule 3; the range is
      *>      checked, docs/CONFORMANCE.md DOC-A.1-179).
      *>   C  PIC 9(3) 999 + 1 = 1000 does not fit the receiver: it is
      *>      raised as the result is STORED (EC-SIZE-TRUNCATION,
      *>      14.7.5 no-phrase rule 4).
      *>   B  PIC 9(3) 10 + 5 = 15 raises nothing.
      *> With the phrase (14.7.5 phrase rule 2): A and C keep their
      *> values, B is stored, "SE" is displayed ONCE and the NOT
      *> phrase is ignored - whichever pair erred first. Before PB229
      *> the evaluation-time raise of A abandoned B and C: B stayed 10.
      *> Without the phrase, under EC-SIZE checking: ONE declarative
      *> run, AFTER all pairs (B already 015 inside it), naming the
      *> LAST erring pair's condition: G1 -> G2 orders A B C, so
      *> TRUNCATION; G3 -> G4 orders C B A, so OVERFLOW.
      *> SUBTRACT CORRESPONDING G5 FROM G6: A -1E308 - 1E308 overflows
      *> during evaluation, B 20 - 5 = 15 is still stored.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB229CORRSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A USAGE FLOAT-LONG VALUE 1.0E308.
          05 B PIC 9(3) VALUE 5.
          05 C PIC 9(3) VALUE 1.
       01 G2.
          05 A USAGE FLOAT-LONG VALUE 1.0E308.
          05 B PIC 9(3) VALUE 10.
          05 C PIC 9(3) VALUE 999.
       01 G3.
          05 C PIC 9(3) VALUE 1.
          05 B PIC 9(3) VALUE 5.
          05 A USAGE FLOAT-LONG VALUE 1.0E308.
       01 G4.
          05 C PIC 9(3) VALUE 999.
          05 B PIC 9(3) VALUE 10.
          05 A USAGE FLOAT-LONG VALUE 1.0E308.
       01 G5.
          05 A USAGE FLOAT-LONG VALUE 1.0E308.
          05 B PIC 9(3) VALUE 5.
       01 G6.
          05 A USAGE FLOAT-LONG VALUE -1.0E308.
          05 B PIC 9(3) VALUE 20.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-P.
           DISPLAY "  DECLARATIVE " FUNCTION EXCEPTION-STATUS
                   " B2=" B OF G2 " B4=" B OF G4.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           ADD CORRESPONDING G1 TO G2
               ON SIZE ERROR DISPLAY "SE"
               NOT ON SIZE ERROR DISPLAY "NS"
           END-ADD
           PERFORM SHOW-G2
           MOVE 10 TO B OF G2
           DISPLAY "NO PHRASE G1 TO G2"
           ADD CORRESPONDING G1 TO G2
           PERFORM SHOW-G2
           DISPLAY "NO PHRASE G3 TO G4"
           ADD CORRESPONDING G3 TO G4
           DISPLAY "B=" B OF G4 " C=" C OF G4
           IF A OF G4 = 1.0E308 DISPLAY "A UNCHANGED" END-IF
           SUBTRACT CORRESPONDING G5 FROM G6
               ON SIZE ERROR DISPLAY "SE"
               NOT ON SIZE ERROR DISPLAY "NS"
           END-SUBTRACT
           DISPLAY "B=" B OF G6
           IF A OF G6 = -1.0E308 DISPLAY "A UNCHANGED" END-IF
           GOBACK.
       SHOW-G2.
           DISPLAY "B=" B OF G2 " C=" C OF G2
           IF A OF G2 = 1.0E308 DISPLAY "A UNCHANGED" END-IF.
       END PROGRAM PB229CORRSIZE.
      *>--- test
      *> id: phrase_order_arithmetic
      *> rules: [GR-14.9.2.4-6, GR-14.9.8.4-2, GR-14.9.26.4-4, FMT-14.9.2.2, FMT-14.9.8.2, FMT-14.9.12.2, FMT-14.9.26.2, FMT-14.9.44.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 5.2.6.4 — the ON SIZE ERROR / NOT ON SIZE ERROR pair is enclosed in CHOICE INDICATORS in every
      *> arithmetic statement's printed general format, so BOTH phrases may be written, each at most once,
      *> IN ANY ORDER. This golden pins the REVERSED order (NOT-then-ON) for all five arithmetic statements
      *> and proves each phrase still binds to its own role: the non-overflowing case must take the NOT
      *> branch, the overflowing case must take the ON branch.
      *> Accepted from 2002: COBOL-85 writes the phrases "in the sequence given in the general formats"
      *> (§1985:IV.2.1), ON before NOT, and ISO/IEC 1989:2002 Annex F.2 item 33 frees the order (kb/Work PB5158).
      *> Regression guard for the defect fixed 2026-07-19 (DEVLOG 927): the grammar admitted only ON-then-NOT,
      *> so every line below was rejected with COBOL0001 "no viable alternative at input 'ON'".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHORDARITH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SMALL   PIC 9(3) VALUE 1.
       01 BIG     PIC 9(3) VALUE 999.
       01 RES     PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO SMALL
               NOT ON SIZE ERROR DISPLAY "ADD-NOT"
               ON SIZE ERROR DISPLAY "ADD-ON"
           END-ADD.
           ADD 500 TO BIG
               NOT ON SIZE ERROR DISPLAY "ADD2-NOT"
               ON SIZE ERROR DISPLAY "ADD2-ON"
           END-ADD.

           MOVE 5 TO SMALL.
           SUBTRACT 1 FROM SMALL
               NOT ON SIZE ERROR DISPLAY "SUB-NOT"
               ON SIZE ERROR DISPLAY "SUB-ON"
           END-SUBTRACT.

           MOVE 2 TO SMALL.
           MULTIPLY 3 BY SMALL
               NOT ON SIZE ERROR DISPLAY "MUL-NOT"
               ON SIZE ERROR DISPLAY "MUL-ON"
           END-MULTIPLY.

           MOVE 900 TO BIG.
           MULTIPLY 5 BY BIG
               NOT ON SIZE ERROR DISPLAY "MUL2-NOT"
               ON SIZE ERROR DISPLAY "MUL2-ON"
           END-MULTIPLY.

           MOVE 10 TO SMALL.
           DIVIDE 2 INTO SMALL
               NOT ON SIZE ERROR DISPLAY "DIV-NOT"
               ON SIZE ERROR DISPLAY "DIV-ON"
           END-DIVIDE.

           COMPUTE RES = 1 + 1
               NOT ON SIZE ERROR DISPLAY "CMP-NOT"
               ON SIZE ERROR DISPLAY "CMP-ON"
           END-COMPUTE.

           COMPUTE RES = 999 * 99
               NOT ON SIZE ERROR DISPLAY "CMP2-NOT"
               ON SIZE ERROR DISPLAY "CMP2-ON"
           END-COMPUTE.

           GOBACK.
       END PROGRAM PHORDARITH.
      *>--- test
      *> id: optional_on_size_error
      *> rules: [GR-14.9.2.4-6, GR-14.9.8.4-2, GR-14.9.44.4-6, FMT-14.9.2.2, FMT-14.9.8.2, FMT-14.9.12.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 5.2.3 — an uppercase word printed WITHOUT an underline is an OPTIONAL WORD: it may be written or
      *> omitted, and omitting it does not change the meaning. In every arithmetic statement's printed general
      *> format the word ON is NOT underlined (SIZE, ERROR and NOT are), so `SIZE ERROR` and `NOT SIZE ERROR`
      *> are legal spellings of the same phrases. Measured rather than assumed: the underline rectangles were
      *> read per word off the PDF on pages 632 (COMPUTE), 644 (DIVIDE) and 703 (MULTIPLY).
      *> Regression guard for the defect fixed 2026-07-27: arithmeticOnSizeError, computeOnSizeError and
      *> mcsExceptionPhrases all required the token ON, so every line below was rejected with COBOL0001
      *> "no viable alternative at input 'SIZE'" — while callOnExceptionPhrase next door already had `ON?`,
      *> so the grammar contradicted itself. This golden pins ON as omittable for all five arithmetic
      *> statements, and proves each phrase still binds to its own role.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPTONSIZEERR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SMALL   PIC 9(3) VALUE 1.
       01 BIG     PIC 9(3) VALUE 999.
       01 RES     PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO SMALL
               SIZE ERROR DISPLAY "ADD-ON"
               NOT SIZE ERROR DISPLAY "ADD-NOT"
           END-ADD.
           ADD 500 TO BIG
               SIZE ERROR DISPLAY "ADD2-ON"
               NOT SIZE ERROR DISPLAY "ADD2-NOT"
           END-ADD.

           MOVE 5 TO SMALL.
           SUBTRACT 1 FROM SMALL
               SIZE ERROR DISPLAY "SUB-ON"
               NOT SIZE ERROR DISPLAY "SUB-NOT"
           END-SUBTRACT.

           MOVE 900 TO BIG.
           MULTIPLY 5 BY BIG
               SIZE ERROR DISPLAY "MUL-ON"
               NOT SIZE ERROR DISPLAY "MUL-NOT"
           END-MULTIPLY.

           MOVE 10 TO SMALL.
           DIVIDE 2 INTO SMALL
               SIZE ERROR DISPLAY "DIV-ON"
               NOT SIZE ERROR DISPLAY "DIV-NOT"
           END-DIVIDE.

           COMPUTE RES = 999 * 99
               SIZE ERROR DISPLAY "CMP-ON"
               NOT SIZE ERROR DISPLAY "CMP-NOT"
           END-COMPUTE.

      *> The omission is independent per phrase: ON may be written on one and omitted on the other, and the
      *> reversed order established by phrase_order_arithmetic must still hold with ON absent.
           COMPUTE RES = 1 + 1
               NOT SIZE ERROR DISPLAY "MIX-NOT"
               ON SIZE ERROR DISPLAY "MIX-ON"
           END-COMPUTE.

           GOBACK.
       END PROGRAM OPTONSIZEERR.
      *>--- test
      *> id: pb155_composite_edges
      *> rules: [SR-14.9.2.3-1, SR-14.9.12.3-4]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155CE.
      *> kb/Work PB155 - the composite of operands on true 14.7.7 r2
      *> premises. (1) A floating-point literal is EXCLUDED from the
      *> composite (r2a's list): 1.5E+3 beside 9(28)V9 leaves the
      *> composite at 29 <= 31 - counting the E-form's characters
      *> rejected this legal ADD with a spurious COBOL0805.
      *> (2) ADD's Format-2 composite excludes the data items after
      *> GIVING (14.9.2.3 SR1b): EW's 2-integer + 29-fraction digit
      *> positions do not count, so A(18 int) + B(4 int) compose at 18
      *> - counting EW would superimpose 18 + 29 = 47 > 31. (The DIVIDE
      *> twin, whose composite DOES count its GIVING receiver, is the
      *> negative pb155-divide-composite-edited.)
      *> (3) DIVIDE's composite excludes ONLY the item after REMAINDER
      *> (14.9.12.3 SR4): the composite is maxInt + maxFrac ACROSS the
      *> superimposed operands, so with Q's 1 fraction digit, counting
      *> R's 31 integer digits would span 31 + 1 = 32 > 31 - the
      *> statement is legal only because identifier-4 is excluded.
      *> 7 / 2 -> Q=3.5 exact; the subsidiary quotient (14.9.12.4 GR6c)
      *> carries Q's digits and decimal-point location, so R =
      *> 7 - 3.5*2 = 0 (GR7).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(28)V9 VALUE 0.
       01 A PIC 9(18) VALUE 12.
       01 B PIC 9(4) VALUE 7.
       01 EW PIC Z9.9(29).
       01 Q PIC 9V9.
       01 R PIC 9(31) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1.5E+3 TO F
           DISPLAY "F=" F
           ADD A TO B GIVING EW
           DISPLAY "E=" EW
           DIVIDE 7 BY 2 GIVING Q REMAINDER R
           DISPLAY "Q=" Q " R=" R
           GOBACK.
       END PROGRAM PB155CE.
      *>--- test
      *> id: da6-alphanumeric-numeric-operand
      *> rules: [SR-14.9.2.3-2, SR-14.9.12.3-1]
      *> portable: unverified
      *>---
      *> ISO 8.8.1.1 - an ELEMENTARY alphanumeric item is not a numeric operand either. The rule covers the
      *> whole alphanumeric family, not just groups; rejecting only the group half would leave a fresh
      *> inconsistency. --permissive accepts it as a digit-decoding extension.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGDA6ALPHANUMERICN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "0012".
       01 R PIC 9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = X + 1.
           STOP RUN.
