*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4592_function_value_rounded_in_the_intermediate_mode
*> rules: [DOC-A.1-123, GR-8.8.1.2-6, RV-15.88.4-1, RV-15.76.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4592 (review round 1, R1-1): a native function value past the 256-bit wide form is exact, and the one place it is
      *> reduced to the SDIDI's 34 significant digits it is reduced in the INTERMEDIATE ROUNDING mode, ROUND DIGIT INCLUDED.
      *>
      *> ISO 15.88.4 r1: SUM is "(argument-11 + argument-12 + ... )"; 15.76.4 r1: RANGE is MAX minus MIN. 11.9.11.2 1): "the rounding
      *> rules that apply to intermediate data items are defined by the implementor"; no OPTIONS paragraph means the default,
      *> NEAREST-AWAY-FROM-ZERO (cite.py: OK 11.9.11.2 1)). The returned value is formed exactly (docs/CONFORMANCE.md DOC-A.1-123, owner
      *> 2026-11-04) and rounds once to 34 digits. A = 3333333333333333333333333333333 (31 digits), A**3 has 92 digits, its first 34 are
      *> 3703703703703703703703703703702592 and the tail starts 592592...: the 35th digit is 5, so the one rounding is UP to ...2593
      *> (Python Decimal, ROUND_HALF_UP; the +1 or -1 beside it sits at the units and moves no digit). A tail cut at exactly 34 digits,
      *> its round digit dropped, gave ...2592. Dividing by 10 ** 58 is an exact shift of that value to a 34-digit integer, and a
      *> PIC 9(31) receiver keeps the low-order 31 digits (unchecked store, 14.7.5).
      *>   SUMP   SUM (A*A*A, 1.0E0) / 10 ** 58             -> 3703703703703703703703703702593
      *>   RANGEP RANGE (A*A*A, 1.0E0) / 10 ** 58           -> A**3 - 1: the same 34 digits, the same round digit: ...2593
      *>   SUMN   SUM (-(A*A*A), -1.0E0) / 10 ** 58         -> the same magnitude, negative (away from zero): -...2593
      *>   SUM2   SUM (A*A*A, A*A*A, 7.0E0) / 10 ** 58      -> 2 * A**3 + 7 starts 7407407407407407407407407405185 | 185: the 35th digit
      *>                                                       is 1, no round up: ...5185 (Python)
      *>   WIDE   SUM (B*B*B, 1.0E0) / 10 ** 40, a 74-digit value on the 256-bit form, the control: ...2592592593
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4592RND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 3333333333333333333333333333333.
       01 B PIC 9(25) VALUE 3333333333333333333333333.
       01 R PIC 9(31).
       01 RS PIC S9(31).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SUM (A * A * A, 1.0E0) / 10 ** 58
           DISPLAY "SUMP   " R
           COMPUTE R = FUNCTION RANGE (A * A * A, 1.0E0) / 10 ** 58
           DISPLAY "RANGEP " R
           COMPUTE RS = FUNCTION SUM (- (A * A * A), -1.0E0) / 10 ** 58
           DISPLAY "SUMN   " RS
           COMPUTE R = FUNCTION SUM (A * A * A, A * A * A, 7.0E0) / 10 ** 58
           DISPLAY "SUM2   " R
           COMPUTE R = FUNCTION SUM (B * B * B, 1.0E0) / 10 ** 40
           DISPLAY "WIDE   " R
           GOBACK.
       END PROGRAM PB4592RND.
*>--- test
*> id: ca5a_prohibited_nested_no_size_error
*> rules: [GR-8.8.1.2-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> CA5 (CONFORMANCE-FIX-QUEUE) part A: ROUNDED MODE IS PROHIBITED tests only THE RESULTANT IDENTIFIER
      *> (ISO 14.7.4.3 GR7); it must NOT be inherited by a NESTED intermediate division (14.7.7 rule 3 NOTE 1 —
      *> ROUNDED applies only to the final transfer). The arithmetic value of (1/3)*0 is 0 for any implementor-
      *> defined intermediate precision (8.8.1.3), and 0 is exactly representable in PIC 99V99, so PROHIBITED does
      *> NOT raise -> NOT ON SIZE ERROR runs, X = 0. Pre-fix the nested 1/3 inherited PROHIBITED and DivideOrThrow
      *> threw a SPURIOUS size error on the inexact intermediate quotient (ON SIZE ERROR ran, X left at 7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA5A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99V99 VALUE 7.
       PROCEDURE DIVISION.
           COMPUTE X ROUNDED MODE IS PROHIBITED = (1 / 3) * 0
               ON SIZE ERROR DISPLAY "SIZE-ERROR"
               NOT ON SIZE ERROR DISPLAY "OK".
           DISPLAY X.
           GOBACK.
END PROGRAM CA5A.
*>--- test
*> id: pb129_store_discipline
*> rules: [GR-8.8.1.2-1, GR-14.9.12.4-4, GR-14.9.12.4-5, GR-14.9.12.4-6]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB129 — the arithmetic store loop's size-error discipline, pinned from three sides.
      *> (1) 14.7.7 r4b: a receiver's PROHIBITED-inexact raise proceeds "to the next resulting data item to
      *> the right" — E (PIC 9V9, 1.0454.. inexact at scale 1) raises and stays 8.8, F (9V99) still stores
      *> 1.04 (the old single try abandoned it at 8.00), and 14.7.5 storing rule 2 keeps both dispositions.
      *> (2) 14.9.12.4 GR6c: 1000/3 into Q PIC 9 overflows -> the quotient's size error fires and identifier-4
      *> stores ONLY "if the size error condition is not raised" — R2 stays 9999 (it stored 0001 before).
      *> (3) 8.8.1.2 r1 / 14.7.4.3: a division under ** is NOT the final transfer — (A2/B2) ** 2 must equal
      *> 1 * (A2/B2) ** 2 (both 11.1111 via the D2 guard-scale technique; the leaked receiver context gave
      *> 11.1086 for the first — multiplying by one changed the value). The no-phrase twin golden
      *> pb129_remainder_no_phrase pins GR6c's capped subsidiary quotient (Q=3 low-digit, R2=991).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB129SD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9V99 VALUE 1.15.
       01 B PIC 9V99 VALUE 1.10.
       01 E PIC 9V9 VALUE 8.8.
       01 F PIC 9V99 VALUE 8.
       01 D PIC 9(4) VALUE 1000.
       01 V PIC 9 VALUE 3.
       01 Q PIC 9 VALUE 7.
       01 R2 PIC 9(4) VALUE 9999.
       01 X PIC 9(2)V9(4).
       01 A2 PIC 9(2) VALUE 10.
       01 B2 PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE A BY B GIVING E ROUNDED MODE IS PROHIBITED F
               ON SIZE ERROR DISPLAY "SE1"
           END-DIVIDE
           DISPLAY "E=" E " F=" F
           DIVIDE V INTO D GIVING Q REMAINDER R2
               ON SIZE ERROR DISPLAY "SE2"
           END-DIVIDE
           DISPLAY "Q=" Q " R2=" R2
           COMPUTE X = (A2 / B2) ** 2
           DISPLAY "X1=" X
           COMPUTE X = 1 * (A2 / B2) ** 2
           DISPLAY "X2=" X
           GOBACK.
END PROGRAM PB129SD.
*>--- test
*> id: pb129_remainder_no_phrase
*> rules: [GR-8.8.1.2-1, GR-14.9.12.4-6, DOC-A.1-70]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB129, PB3975 — the NO-PHRASE dispositions. 14.7.5 no-phrase rule 4 sends the quotient's
      *> size error to 14.6.13.1.3 8), which leaves the receivers to the implementor (CONFORMANCE.md
      *> DOC-A.1-70, following GnuCOBOL 3.2): the over-wide quotient stores its LOW-ORDER digit (Q=3), and
      *> the remainder is still stored, formed from the quotient truncated at identifier-3's scale with
      *> every integer digit, so R2 = 1000 - 333*3 = 1 (0001). 14.9.12.4 6) c)'s digit count governs only
      *> a quotient that raised no size error. GnuCOBOL 3.2 prints the same two lines. And the CA5
      *> sibling: (1/3) ** 0 under ROUNDED MODE IS PROHIBITED is exactly 1.00 — the nested division computes
      *> at the D2 guard scale with truncation, never at the receiver's PROHIBITED mode (the leak raised a
      *> spurious EC-SIZE-TRUNCATION here before).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB129NP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9(4) VALUE 1000.
       01 V PIC 9 VALUE 3.
       01 Q PIC 9.
       01 R2 PIC 9(4).
       01 X PIC 99V99.
       PROCEDURE DIVISION.
       MAIN.
           DIVIDE V INTO D GIVING Q REMAINDER R2
           DISPLAY "Q=" Q " R2=" R2
           COMPUTE X ROUNDED MODE IS PROHIBITED = (1 / 3) ** 0
           DISPLAY "X=" X
           GOBACK.
END PROGRAM PB129NP.
*>--- test
*> id: pb18_native_power_exact_and_rule6
*> rules: [GR-8.8.1.2-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> NATIVE ** IS EXACT WHEN THE RESULT FITS, AND SS8.8.1.2 RULE 6 BINDS IT.
      *> 8.8.1.3 makes native arithmetic implementor-defined, so the TECHNIQUE is ours to choose; CLAUDE.md rule 1
      *> sends the choice to GnuCOBOL, whose run-time power is an exact mpz_pow_ui, and the owner decided on
      *> 2026-11-04 (kb/Work PB4569) that an integer power is exact while its value fits the wide form, superseding
      *> the decision of 2026-08-03 ("exact Int128 while it fits, a double approximation past it"). What is NOT
      *> implementor-defined is rule 6, whose own title is
      *> "Native, standard-binary, and standard-decimal arithmetic" - it binds native ** exactly as it binds the
      *> SDIDI one, and two of its three parts are mandatory 'shall' requirements.
      *>
      *> ⛔ THIS GOLDEN EXISTS BECAUSE THREE THINGS WERE WRONG AT ONCE (fix-queue PB18 + PB28 + PB32).
      *>   10 ** 30   returned 1000000000000000071935427891953  - a double artifact where Int128 holds it exactly,
      *>              contradicting our OWN documented native technique (numeric design D3).
      *>   0 ** 0     returned 1 with NO SIZE ERROR - IEEE's convention, not COBOL's (rule 6a).
      *>   -2 ** 0.5  returned 0 with NO SIZE ERROR - Math.Pow yields NaN and FromDouble quantized it to zero
      *>              (rule 6c). CobolDec.Pow had enforced both legs since it was written; every NATIVE arm
      *>              ignored them, so the same program answered differently depending only on whether an
      *>              ARITHMETIC clause was present.
      *>
      *> ⚠ AND THE FIX HAD TO NOT BREAK THE CASES THAT WERE ALREADY RIGHT. A negative exponent is rule 6's
      *> RECIPROCAL and is not an integer, so an exact-integer arm that ignores the landing scale turns
      *> 2 ** -2 into 0 - a regression the first cut introduced and probing caught. A fractional BASE with a
      *> data-item or negative exponent lands on the SDIDI, which owns its scale at run time (a scale-s base to the n
      *> has scale s*n and no compile-time scale).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB18POWER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B31 PIC 9(31).
       01 R   PIC S9(9)V9(4).
       01 I   PIC S9(9).
       01 N   PIC S9(4)V9(4) VALUE -2.
       01 H   PIC S9(4)V9(4) VALUE 0.5.
       01 A   PIC S9(18)     VALUE 100000000.
       01 D   PIC S9(18)     VALUE 1000000007.
       PROCEDURE DIVISION.
      *> PB18 - exact, not an approximation. Int128 holds 10^30; the old answer ended ...071935427891953.
           COMPUTE B31 = 10 ** 30
           DISPLAY "POW-EXACT=" B31
      *> PB28 rule 6a - a zero base requires an exponent greater than zero.
           MOVE 7 TO I
           COMPUTE I = 0 ** 0 ON SIZE ERROR DISPLAY "R6A-SIZE-ERROR"
           END-COMPUTE
           DISPLAY "R6A-RECEIVER=" I
      *> PB28 rule 6c - a negative base requires an integer exponent.
           MOVE 7 TO R
           COMPUTE R = N ** H ON SIZE ERROR DISPLAY "R6C-SIZE-ERROR"
           END-COMPUTE
           DISPLAY "R6C-RECEIVER=" R
      *> ⚠ THE CASES THAT MUST BE UNAFFECTED.
           COMPUTE R = 2 ** -2
           DISPLAY "NEG-EXP=" R
           COMPUTE R = N ** 3
           DISPLAY "NEG-BASE-INT-EXP=" R
           COMPUTE R = 1.5 ** 2
           DISPLAY "FRAC-BASE=" R
           COMPUTE I = 2 ** 10
           DISPLAY "SMALL=" I
      *> PB32's remaining half: a function's value must not depend on the SHAPE of its receiver (15.4).
      *> `A ** 2` was exact under COMPUTE and binary64 under DISPLAY / an IF subject, which routed FUNCTION MOD
      *> to a DIFFERENT BODY: 930000007 against 930000008, so the relation below evaluated FALSE.
           COMPUTE I = FUNCTION MOD(A ** 2, D)
           DISPLAY "MOD-COMPUTE=" I
           DISPLAY "MOD-DISPLAY=" FUNCTION MOD(A ** 2, D)
           IF FUNCTION MOD(A ** 2, D) = 930000007
               DISPLAY "MOD-SHAPES-AGREE=YES"
           ELSE
               DISPLAY "MOD-SHAPES-AGREE=NO"
           END-IF
           GOBACK.
END PROGRAM PB18POWER.
*>--- test
*> id: pb4592_function_value_rounded_in_the_intermediate_mode_85
*> rules: [GR-8.8.1.2-6]
*> portable: unverified
*>---
      *> kb/Work PB4592 (review round 1, R1-1): the refused twin of pb4592_function_value_rounded_in_the_intermediate_mode. The program is
      *> witnessed with floating-point numeric literals (1.0E0), which COBOL-2002 introduced (ISO 8.3.3.3.3 1)), so under --std 85 it is
      *> refused at the literal and the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4592RN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 3333333333333333333333333333333.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SUM (A * A * A, 1.0E0) / 10 ** 58
           DISPLAY "SUMP   " R
           STOP RUN.
       END PROGRAM PB4592RN85.
*>--- test
*> id: l1_compute_composite_exempt
*> rules: [GR-8.8.1.2-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:8.8.1.2 7 — "Arithmetic expressions allow the user to combine arithmetic operations without the
      *> restrictions on composite of operands and receiving data items."  DERIVED, not observed:
      *>   §2023:14.7.7 SR2a restricts "ADD, DIVIDE, MULTIPLY, and SUBTRACT statements when native arithmetic is in
      *>   effect" — "the composite of operands shall not contain more than 31 digits".  COMPUTE is ABSENT from
      *>   that list of four verbs, and §2023:14.7.7 SR2 defines the composite as "a hypothetical data item
      *>   resulting from the superimposition of specified operands in a statement aligned on their decimal
      *>   points" — that sentence is rule 2's OWN trailing paragraph, indented level with a) and b) and
      *>   defining the term for both, not part of b); cite.py --check answers "2) b)" only because its
      *>   ordinal tracker carries the last seen letter into an unlettered trailing paragraph.
      *>   §2023:14.9.2.3 SR1a makes ADD format 1's composite "all of the operands in the statement", which
      *>   for `ADD a TO b` includes b — the RECEIVING data item.  One absence therefore covers BOTH halves of
      *>   rule 7, the operand half and the receiving-data-item half.  §2023:14.9.8.3 imposes no composite rule on
      *>   COMPUTE, and §2023:14.9.8.4 GR1 b routes arithmetic-expression-1 to §2023:8.8.1, where rule 7 is the exemption
      *>   ("Otherwise, arithmetic-expression-1 is evaluated to produce an algebraic value according to the
      *>   specifications in 8.8.1, Arithmetic expressions."; cite.py --check reports that text as "1) a)"
      *>   because specs/ISO_COBOL_2023.md:23167 has lost b)'s indentation — §2023:14.9.8.4 GR2, "The value obtained
      *>   according to rule 1 is then stored", proves it is rule 1's sub-item b); reported with this batch).
      *> THE OPERANDS: L1CA is 18 integer digits and no fraction digits; L1CB is 1 integer digit and 17 fraction
      *> digits.  Superimposed aligned on their decimal points that is max(18,1) + max(0,17) = 35 digits, which
      *> exceeds 31.  So `ADD L1CA TO L1CB` is ILLEGAL — conformance:cases/8.8.1.2-Native-standard-binary-and-standard-decimal/l1-add-composite-over-31 is the
      *> ARMED COMPLEMENT that pins the rejection over these very pictures — while every COMPUTE below combines
      *> the same operands legally.  Without that complement a green run here would be no evidence at all.
      *> NATIVE arithmetic is in effect (no OPTIONS paragraph, §2023:8.8.1.3), which is the only mode in which
      *> §2023:14.7.7 SR2 applies and therefore the only mode in which rule 7's exemption has any bite.
      *> THE VALUES avoid §2023:8.8.1.3's implementor-defined intermediate entirely: 7 and 0.5 are exact, every
      *> operation below is an addition, subtraction or multiplication of exact multiples of one half, and no
      *> intermediate needs more than three significant digits or a division.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CMP01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L1CA PIC 9(18)   VALUE 7.
       01 L1CB PIC 9V9(17) VALUE 0.5.
       01 L1CR PIC 9(4)V99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
      *> Two operands, 35-digit composite, one operator.
           COMPUTE L1CR = L1CA + L1CB.
           DISPLAY "SUM    =" L1CR.
      *> "Combine arithmetic operations" — multiplication and addition and subtraction in one expression over
      *> the same 35-digit-composite operands.  §2023:8.8.1.2 GR2 puts multiplication above addition/subtraction, so
      *> this is (L1CA * 2) - (L1CB * 4) + 1 = 14 - 2 + 1.
           COMPUTE L1CR = L1CA * 2 - L1CB * 4 + 1.
           DISPLAY "COMBINE=" L1CR.
      *> §2023:8.8.1.2 GR1 — parenthesized grouping over the same operands: (7 - 1) * (0.5 + 0.5).
           COMPUTE L1CR = (L1CA - 1) * (L1CB + L1CB).
           DISPLAY "PARENS =" L1CR.
           GOBACK.
END PROGRAM L1CMP01.
*>--- test
*> id: l1-add-composite-over-31
*> rules: [GR-8.8.1.2-7, SR-14.7.7-2]
*> portable: unverified
*>---
*> ISO 14.7.7 rule 2 a) - for "ADD, DIVIDE, MULTIPLY, and SUBTRACT statements when native arithmetic is in
*> effect ... the composite of operands shall not contain more than 31 digits", the composite being
*> (rule 2) "a hypothetical data item resulting from the superimposition of specified operands in a
*> statement aligned on their decimal points" - that sentence is rule 2's OWN trailing paragraph, indented
*> level with a) and b) and defining the term for both, NOT part of b); cite.py --check answers "2) b)"
*> only because its ordinal tracker carries the last seen letter into an unlettered trailing paragraph.
*> 14.9.2.3 SR1 a) determines ADD format 1's composite "by using all of the operands in the statement" -
*> identifier-2 is both an operand and the receiver, so the receiving item is superimposed too.
*> L1DA is 18 integer digits; L1DB is 1 integer + 17 fraction digits; aligned on
*> the decimal point that is 18 + 17 = 35 digits, over the 31-digit cap.  Native arithmetic is in effect (no
*> OPTIONS paragraph, 8.8.1.3), which is the condition rule 2 states.
*> THIS IS THE ARMED COMPLEMENT of conformance:cases/8.8.1.2-Native-standard-binary-and-standard-decimal/l1_compute_composite_exempt: the SAME two items are legal
*> in a COMPUTE, because 8.8.1.2 rule 7 exempts arithmetic expressions from exactly this restriction.  Without
*> this fixture the positive golden would only show that some COMPUTE compiles, not that the restriction it is
*> exempt from is real and enforced.
IDENTIFICATION DIVISION.
PROGRAM-ID. L1CMP02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L1DA PIC 9(18)   VALUE 7.
01 L1DB PIC 9V9(17) VALUE 0.5.
PROCEDURE DIVISION.
MAIN.
    ADD L1DA TO L1DB.
    STOP RUN.
