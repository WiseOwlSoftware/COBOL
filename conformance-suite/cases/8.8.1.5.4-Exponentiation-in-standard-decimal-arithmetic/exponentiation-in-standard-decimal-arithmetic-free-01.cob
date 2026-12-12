*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_sdidi_pow_zero_exponent
*> rules: [GR-8.8.1.5.4-1, GR-8.8.1.5.4-4, GR-14.7.5-1, GR-14.7.5-L3.1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:8.8.1.5.4 1 and §2023:8.8.1.5.4 4 — exponentiation at a ZERO exponent under STANDARD-DECIMAL.
      *> ⚠ CLAUSE IDENTITY: §2023:8.8.1.4.4 (standard-BINARY exponentiation) carries rules 1 and 4 in VERBATIM the
      *> same words.  The rules pinned here are the §2023:8.8.1.5.4 ones, which is why the program declares
      *> ARITHMETIC IS STANDARD-DECIMAL — the ONE thing that selects this clause over its twin.
      *> Nothing in the corpus wrote `** 0` under standard-decimal: conformance:2023/pb18_native_power_exact_
      *> and_rule6 exercises 5 ** 0 and 0 ** 0 but declares no OPTIONS paragraph, so it is native arithmetic
      *> (§2023:8.8.1.3) and closes §2023:8.8.1.2 6 a on the native arm only.
      *>
      *> r1 — "When operand-2 is zero and operand-1 is other than zero, the result shall be equivalent to the
      *> evaluation of the arithmetic expression", that expression being the display paragraph (1) that
      *> follows the sentence in the standard — "(1)" is a paragraph of its own, NOT part of the quotable rule
      *> text, and a quotation that splices it onto the sentence does not pass cite.py --check.  Exactly one,
      *> then; r1 states no restriction on operand-1's
      *> SIGN or SCALE, and §2023:8.8.1.5.2 NOTE 1 ("An SDIDI can contain the unique values +0 and -0.  For purposes
      *> of numeric processing and sign tests in COBOL, both values are treated as the unique value 0") makes
      *> every spelling of a zero exponent the same operand-2.  The six r1 legs vary exactly those axes: a
      *> positive base, a NEGATIVE base, a fractional base, a zero exponent held in a signed data item, a
      *> zero exponent written as a scaled literal, and a zero exponent written as a floating-point literal.
      *> The negative base is admitted, not excluded: §2023:8.8.1.2 6 c requires only that "the evaluation of the
      *> exponent shall result in an integer" when the base is less than zero, and 0 is an integer.
      *> The relation leg compares the SDIDI intermediate against the literal 1 directly — r1's "equivalent to
      *> the evaluation of the arithmetic expression" — with (1) as that expression — is an EXACT claim, not a
      *> rounded one.
      *>
      *> r4 — "When both operand-1 and operand-2 are equal to zero, the EC-SIZE-EXPONENTIATION exception
      *> condition is set to exist."  §2023:8.8.1.2 6 a, which the clause preamble applies "regardless of the mode
      *> of arithmetic that is in effect", adds "the size error condition is raised" for the same operands, so
      *> §2023:14.7.5's SIZE-ERROR-phrase rules apply: rule 1 says "the values of all of the resultant data items
      *> remain unchanged from the values they had at the start of the execution of the arithmetic statement"
      *> and rule 3 transfers control to the phrase.  The receiver therefore still reads 7.  FUNCTION
      *> EXCEPTION-STATUS answers with the condition's own name — §2023:15.33.3 1: "A 31-character, left-justified,
      *> alphanumeric character string that is the exception-name" and "all unused characters are alphanumeric
      *> spaces" — so the bracketed field is 22 name characters and 9 spaces.
      *> The WHEN leg observes r4's own words (the exception CONDITION being set) through an exception-name
      *> dispatch rather than through §2023:8.8.1.2 6 a's size error condition, and it is a separate statement with
      *> no SIZE ERROR phrase because §2023:14.7.5 says that when one is specified "no statements in an applicable
      *> WHEN phrase in a containing PERFORM statement are executed".
      *>
      *> THE ARMED COMPLEMENT (last two legs): a zero base with a POSITIVE exponent SATISFIES §2023:8.8.1.2 6 a's
      *> precondition, r4 does not apply (operand-2 is not zero), and §2023:8.8.1.5.4 2 c makes 0 ** 3 the exact
      *> ((0 * 0) * 0) = 0 with no size error.  Without this the raises above would be no evidence that the
      *> gate discriminates — an implementation that rejected every zero base would look identical.
      >>TURN EC-SIZE-EXPONENTIATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SDP01.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1P-R   PIC 9V9(4).
       01 L1P-K   PIC 9(4).
       01 L1P-POS PIC S9(4)V9(4) VALUE 7.5.
       01 L1P-NEG PIC S9(4)V9(4) VALUE -3.25.
       01 L1P-ZE  PIC S9(4)V9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE L1P-R = L1P-POS ** 0.
           DISPLAY "POSBASE=" L1P-R.
           COMPUTE L1P-R = L1P-NEG ** 0.
           DISPLAY "NEGBASE=" L1P-R.
           COMPUTE L1P-R = 0.125 ** 0.
           DISPLAY "FRACBAS=" L1P-R.
           COMPUTE L1P-R = L1P-POS ** L1P-ZE.
           DISPLAY "ZEROITM=" L1P-R.
           COMPUTE L1P-R = L1P-POS ** 0.000.
           DISPLAY "ZSCALED=" L1P-R.
           COMPUTE L1P-R = L1P-POS ** 0.0E+0 END-COMPUTE.
           DISPLAY "ZFLOATE=" L1P-R.
           IF L1P-POS ** 0 = 1
               DISPLAY "EXACT1 =EQ"
           ELSE
               DISPLAY "EXACT1 =NE"
           END-IF.
           MOVE 7 TO L1P-K.
           COMPUTE L1P-K = 0 ** 0
               ON SIZE ERROR DISPLAY "R4PHRSE=[" FUNCTION EXCEPTION-STATUS "]"
               NOT ON SIZE ERROR DISPLAY "R4PHRSE=NO-SIZE-ERROR"
           END-COMPUTE.
           DISPLAY "R4RECVR=" L1P-K.
           SET LAST EXCEPTION TO OFF.
           PERFORM
               COMPUTE L1P-K = L1P-ZE ** L1P-ZE
           WHEN EC-SIZE-EXPONENTIATION
               DISPLAY "R4WHEN =[" FUNCTION EXCEPTION-STATUS "]"
               RESUME AT NEXT STATEMENT
           END-PERFORM.
           MOVE 7 TO L1P-K.
           COMPUTE L1P-K = 0 ** 3
               ON SIZE ERROR DISPLAY "COMPLMT=SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "COMPLMT=NO-SIZE-ERROR"
           END-COMPUTE.
           DISPLAY "COMRECV=" L1P-K.
           GOBACK.
END PROGRAM L1SDP01.
*>--- test
*> id: pb167_sdidi_exponentiation
*> rules: [GR-8.8.1.5.4-2, GR-8.8.1.5.4-3, RV-15.4.1-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB167 - owner decision D-C (2026-08-30): FUND the SDIDI exponentiation development.
      *> 8.8.1.5.4 r2e leaves the equivalent arithmetic expression for a non-integer exponent to the
      *> implementor but binds the DEVELOPMENT - "Operands used in the development of that value shall be in
      *> SDIDI form.  All additions, subtractions, multiplications and divisions performed in the development
      *> of the result shall be performed in accordance with the corresponding rules in ISO/IEC 60559:2020."
      *> The development is now exp(operand-2 x ln operand-1) carried entirely on CobolDec (decimal128)
      *> operations - no binary64 bridge anywhere - with ONE special case:
      *>
      *>   |operand-2| = 1/2  ->  FUNCTION SQRT(operand-1), and r3's 1/(operand-1 ** 1/2) at -1/2.
      *>
      *> SQRT is the one 15 function whose standard-decimal returned value the standard fixes EXACTLY
      *> (15.84.4 r2: "the absolute value of the exact square root of argument-1 rounded to 34 digits
      *> according to the rules for standard-decimal arithmetic"), so choosing it as the r2e equivalent
      *> expression makes b ** 0.5 and FUNCTION SQRT(b) equal BY CONSTRUCTION - 15.4.1 r1 consistency
      *> rather than luck.  Before D-C both were binary64 approximations and the two DISAGREED.
      *>
      *> The pinned digits: the SQRT lines are the spec-exact value (15.84.4 r2), truncated by the receiver
      *> (14.7.4 - no ROUNDED phrase).  The transcendental lines show 21 significant digits of the true value;
      *> the development carries more than that but 8.8.1.5.2's 34-digit per-operation rounding means an
      *> r2e development can never promise all 34, so the goldens deliberately stop short of the last digits
      *> (CONFORMANCE.md 7 records the determination in those terms).
      *>
      *> r3 (a NEGATIVE operand-2) is NOT implementor latitude - r2's latitude is scoped "When the value of
      *> operand-2 is greater than zero", and r3 fixes the outer expression as a DIVISION:
      *>
      *>   operand-2 < 0  ->  (1 / (operand-1 ** FUNCTION ABS (operand-2)))
      *>
      *> The reciprocal is now written ONCE, in CobolDec.Pow, over |operand-2| - so every arm below it is
      *> r3-correct by construction rather than by which arm the operands happened to reach.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB167SDX.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R10 PIC 9V9(25).
       01 R2  PIC 9V9(25).
       01 Q1  PIC 9V9(20).
       01 Q2  PIC 9V9(20).
       01 Q3  PIC 9V9(20).
       01 Q4  PIC 9V9(20).
       01 N1  PIC S9V9(15).
       01 N2  PIC S9V9(15).
       01 DLT PIC 9V9(4).
       01 U1  PIC 9V9(13).
       PROCEDURE DIVISION.
      *> r2e at 1/2 IS FUNCTION SQRT - the identity, in both directions, and against EXP10 (15.35.4 r1:
      *> EXP10's equivalent arithmetic expression is (10 ** argument-1)).
           IF 10 ** 0.5 = FUNCTION SQRT(10)
             DISPLAY "SQRT10=EQ" ELSE DISPLAY "SQRT10=NE" END-IF.
           IF FUNCTION EXP10(0.5) = FUNCTION SQRT(10)
             DISPLAY "EXP10 =EQ" ELSE DISPLAY "EXP10 =NE" END-IF.
      *> ...and the function against its OWN equivalent arithmetic expression, directly.  15.4.1 NOTE 1 item 3
      *> permits an EAE's result to be implementor-defined when a COMPOSING expression is - here 8.8.1.5.4 r2e's
      *> non-integer power - and 15.4.1 NOTE 2 demands the permission deliver ONE value.  RV-15.4.1-3 was
      *> refuted to PARTIAL on the observation that no leg asserted this identity; it does now.
           IF FUNCTION EXP10(0.5) = 10 ** 0.5
             DISPLAY "EAE10 =EQ" ELSE DISPLAY "EAE10 =NE" END-IF.
           IF 2 ** 0.5 = FUNCTION SQRT(2)
             DISPLAY "SQRT2 =EQ" ELSE DISPLAY "SQRT2 =NE" END-IF.
      *> 8.8.1.5.4 r3 - a negative exponent is 1 / (operand-1 ** ABS(operand-2)).
           IF 2 ** -0.5 = 1 / FUNCTION SQRT(2)
             DISPLAY "RECIP =EQ" ELSE DISPLAY "RECIP =NE" END-IF.
           COMPUTE R10 = 10 ** 0.5.
           DISPLAY "R10   =" R10.
           COMPUTE R2 = 2 ** 0.5.
           DISPLAY "R2    =" R2.
      *> The general r2e development.
           COMPUTE Q1 = 2 ** 0.25.
           DISPLAY "Q1    =" Q1.
           COMPUTE Q2 = 7 ** 0.125.
           DISPLAY "Q2    =" Q2.
           COMPUTE Q3 = 0.5 ** 0.75.
           DISPLAY "Q3    =" Q3.
           COMPUTE Q4 = 2 ** -0.5.
           DISPLAY "Q4    =" Q4.
      *> The past-loop-bound INTEGER escape is the SAME r2e development (it used to be a second, different
      *> binary64 one).  A negative base keeps the sign its exponent's exact PARITY gives it - the old log
      *> decomposition took log10|b| and never restored it, so the odd case answered POSITIVE.
           COMPUTE N1 = (-1.0000001) ** 600001.
           DISPLAY "ODD   =" N1.
           COMPUTE N2 = (-1.0000001) ** 600002.
           DISPLAY "EVEN  =" N2.
      *> 8.8.1.5.4 r3 IS THE SAME CONSTRUCTION FOR EVERY NEGATIVE EXPONENT, not only -1/2 (kb/Work
      *> PB266).  r3's reciprocal used to be spelled in two of the four arms, so the general non-integer
      *> arm and the past-loop-bound integer escape carried the SIGN INSIDE the exp argument and answered
      *> something else: 2 ** -0.25 gave ...4762332146 where 1 / (2 ** 0.25) is ...4762332141.  A relation
      *> between two SDIDI intermediates compares them EXACTLY, so these four lines see the 34th digit.
           IF 2 ** -0.25 = 1 / (2 ** 0.25)
             DISPLAY "R3GEN =EQ" ELSE DISPLAY "R3GEN =NE" END-IF.
           IF 7 ** -0.125 = 1 / (7 ** 0.125)
             DISPLAY "R3PW7 =EQ" ELSE DISPLAY "R3PW7 =NE" END-IF.
      *> ...and on both sides of the 500000 loop bound, where r3 used to be DISCONTINUOUS - honoured
      *> below it by the square-and-multiply arm's own division, broken above it by the escape.
           IF 1.0000001 ** -600001 = 1 / (1.0000001 ** 600001)
             DISPLAY "R3FAR =EQ" ELSE DISPLAY "R3FAR =NE" END-IF.
           IF 1.0000001 ** -500000 = 1 / (1.0000001 ** 500000)
             DISPLAY "R3NEAR=EQ" ELSE DISPLAY "R3NEAR=NE" END-IF.
      *> ...and the divergence was never confined to a relation: an SDIDI subtraction of two near-equal
      *> values is EXACT, so an ordinary cancellation lifted the 34th digit into a DISPLAY.  This line
      *> printed 05000 before the fix (a gap of 5E-34) and prints 00000 after it.
           COMPUTE DLT = (2 ** -0.25 - 1 / (2 ** 0.25)) * 10 ** 33.
           DISPLAY "R3DLT =" DLT.
      *> The NEAR-UNIT logarithm band (kb/Work PB269) and the escape's exponent (kb/Work PB267), in one
      *> line.  1 + 10**-33 is the closest SDIDI value to one; the ln reduction's three square roots used
      *> to cancel the whole of b-1 into their own rounding and return ln b = 0, and the escape used to
      *> replace an exponent past the long range with 9223372036854775807 - so this answered a flat
      *> 1.0000000000000.  The value is exp(10**20 x ln(1 + 10**-33)) = 1.0000000000001000000000000005.
           COMPUTE U1 = 1.000000000000000000000000000000001E+0 ** 1.0E+20.
           DISPLAY "NEARU =" U1.
           GOBACK.
END PROGRAM PB167SDX.
*>--- test
*> id: exp_standard_decimal_eae
*> rules: [GR-8.8.1.5.4-2, RV-15.4.1-3, RV-15.4.1-L2.1, RV-15.4.1-L2.2, FMT-15.27.2, FMT-15.35.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work R18 (ledger F15/F19) - EXP / EXP10 / E / PI under ARITHMETIC IS STANDARD-DECIMAL.
      *> Derived from ISO/IEC 1989:2023:
      *>   15.4.1 r1   - under a standard mode "the returned value shall equal the value of the
      *>                 equivalent arithmetic expression" (NOTE 2: function = EAE is a TRUE relation).
      *>   15.34.4 r1  - EXP's EAE is (FUNCTION E ** (argument-1)).
      *>   15.35.4 r1  - EXP10's EAE is (10 ** (argument-1)); 8.8.1.5.4 r2a-d make an INTEGER power of
      *>                 an exact base EXACT (repeated SDIDI multiplication) - 10**23 is exactly 10^23,
      *>                 never binary64's 99999999999999991611392.
      *>   15.27.3 r3  - E is exactly  2.718281828459045235360287471352662 (34 digits); a fixed-point
      *>                 receiver caps at 31 digits (8.3.3.3.2), so the 9V9(30) stores below hold the
      *>                 constant TRUNCATED at 30 fraction digits (the no-ROUNDED default, 14.7.4).
      *>   15.73.3 r3  - PI is exactly 3.141592653589793238462643383279503 (34 digits).
      *>   15.4.1      - "the returned value is the same for all instances of a given function within a
      *>                 single execution": the two EXP10(0.5) receivers below hold prefixes of ONE SDIDI -
      *>                 before R18 they held two DIFFERENT quantizations.
      *>   15.84.4 r2  - since owner decision D-C (kb/Work PB167) the 8.8.1.5.4 r2e equivalent expression
      *>                 chosen at |operand-2| = 1/2 is FUNCTION SQRT(operand-1), whose standard-decimal
      *>                 value the standard fixes EXACTLY ("the exact square root of argument-1 rounded to
      *>                 34 digits"), so P17 below is the SPEC's sqrt(10) truncated at 17 fraction digits -
      *>                 3.16227766016837933, not the old binary64 development's ...950 (wrong from the
      *>                 17th significant digit). pb167_sdidi_exponentiation pins the identity itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R18EXPSD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E30  PIC 9V9(30).
       01 PI30 PIC 9V9(30).
       01 R25  PIC 9(25).
       01 P09  PIC 9V9(9).
       01 P17  PIC 9V9(17).
       PROCEDURE DIVISION.
           IF FUNCTION EXP(2) = FUNCTION E ** 2
             DISPLAY "EXP-EAE=EQ"
           ELSE
             DISPLAY "EXP-EAE=NE"
           END-IF.
           COMPUTE R25 = FUNCTION EXP10(23).
           DISPLAY "E23=" R25.
           COMPUTE E30 = FUNCTION E.
           DISPLAY "E=" E30.
           COMPUTE PI30 = FUNCTION PI.
           DISPLAY "PI=" PI30.
           COMPUTE P09 = FUNCTION EXP10(0.5).
           COMPUTE P17 = FUNCTION EXP10(0.5).
           DISPLAY "P09=" P09.
           DISPLAY "P17=" P17.
           GOBACK.
END PROGRAM R18EXPSD.
*>--- test
*> id: pb76_sdidi_subprecision_rounding
*> rules: [GR-8.8.1.5.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB76 - the SDIDI final transfer's rounding decision for a value FAR BELOW the receiver's precision.
      *> 14.7.4.3 r4 (NEAREST-AWAY-FROM-ZERO, implied by ROUNDED): "the arithmetic value is rounded to the
      *> nearest value that can be represented in the resultant identifier. If two such values are equally
      *> near, the value farther from zero is chosen." 10**-20 into V9(9) is nowhere near a tie - its nearest
      *> representable value is 0. The defect: CobolDec.DivRemPow10's past-the-carrier marker was (0, 1, 2)
      *> - EXACTLY HALF - so every NEAREST mode lifted a sub-precision value to one unit (0.000000001), and
      *> the marker carried no sign, so AWAY-FROM-ZERO / TOWARD-GREATER of a negative value went toward +inf.
      *> The 34-digit significand makes the shape common: 1/10**20 is 10**33 x 10**-53, 44 places below scale 9.
      *> N20/N50/NF50: NEAREST (implied) -> 0.000000000. E20: NEAREST-EVEN -> 0. AZ20/AZN20: r3 AWAY-FROM-ZERO
      *> -> the nearest value farther from zero, +/-0.000000001, in the VALUE's direction. TG-N: TOWARD-GREATER
      *> of a negative sub-precision value -> 0 (r8: the nearest value greater); TL-N: TOWARD-LESSER ->
      *> -0.000000001 (r9). T20: TRUNCATION (r10) -> 0. TIE/BELOW: controls at scale - 5E-10 (an exact tie)
      *> rounds away to 0.000000001, 4E-10 to 0 - the sub-precision case must agree with the below-half case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB76SUBPREC.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R9   PIC S9(9)V9(9).
       01 E9   PIC -(9)9.9(9).
       PROCEDURE DIVISION.
           COMPUTE R9 ROUNDED = 10 ** -20.
           MOVE R9 TO E9.
           DISPLAY "N20=" E9.
           COMPUTE R9 ROUNDED = 10 ** -50.
           MOVE R9 TO E9.
           DISPLAY "N50=" E9.
           COMPUTE R9 ROUNDED = FUNCTION NUMVAL-F("1E-50").
           MOVE R9 TO E9.
           DISPLAY "NF50=" E9.
           COMPUTE R9 ROUNDED MODE NEAREST-EVEN = 10 ** -20.
           MOVE R9 TO E9.
           DISPLAY "E20=" E9.
           COMPUTE R9 ROUNDED MODE AWAY-FROM-ZERO = 10 ** -20.
           MOVE R9 TO E9.
           DISPLAY "AZ20=" E9.
           COMPUTE R9 ROUNDED MODE AWAY-FROM-ZERO = 0 - 10 ** -20.
           MOVE R9 TO E9.
           DISPLAY "AZN20=" E9.
           COMPUTE R9 ROUNDED MODE TOWARD-GREATER = 0 - 10 ** -20.
           MOVE R9 TO E9.
           DISPLAY "TG-N=" E9.
           COMPUTE R9 ROUNDED MODE TOWARD-LESSER = 0 - 10 ** -20.
           MOVE R9 TO E9.
           DISPLAY "TL-N=" E9.
           COMPUTE R9 ROUNDED MODE TRUNCATION = 10 ** -20.
           MOVE R9 TO E9.
           DISPLAY "T20=" E9.
           COMPUTE R9 ROUNDED = FUNCTION NUMVAL-F("5E-10").
           MOVE R9 TO E9.
           DISPLAY "TIE=" E9.
           COMPUTE R9 ROUNDED = FUNCTION NUMVAL-F("4E-10").
           MOVE R9 TO E9.
           DISPLAY "BELOW=" E9.
           GOBACK.
       END PROGRAM PB76SUBPREC.
