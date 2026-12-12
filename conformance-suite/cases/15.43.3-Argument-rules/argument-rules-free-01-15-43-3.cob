*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: algebraic-udf-argument
*> rules: [AR-15.43.3-1]
*> portable: unverified
*>---
      *> kb/Work R26 (ledger F76) - 15.43.3 r1 admits a DATA ITEM and "shall not be an integer
      *> function or numeric function"; the exclusion must be written because 8.5.2.12 items 6/7
      *> make FUNCTIONS category numeric too. A user-defined function's result binds to a
      *> synthesized caller temp that wears the same bound shape as declared data, so this folded
      *> +9999 from the TEMP's PICTURE before the IsCompilerTemp discrimination landed.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. R26-FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R-OUT PIC S9(4).
       PROCEDURE DIVISION RETURNING R-OUT.
           MOVE 7 TO R-OUT.
           GOBACK.
       END FUNCTION R26-FN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. R26NEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION R26-FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION HIGHEST-ALGEBRAIC(FUNCTION R26-FN).
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: l1-highest-algebraic-category
*> rules: [AR-15.43.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.43.3 AR1 — "Argument-1 shall be a data item of category numeric or numeric-edited and shall
      *> not be an integer function or numeric function."
      *>
      *> THE CATEGORY CONJUNCT, which no fixture in the corpus held. WS-X IS a data item, so it satisfies the
      *> first half; what it fails is the second. §2023:8.5.2.1 Table 2 gives an elementary item described PIC X
      *> the category ALPHANUMERIC — neither of the two categories r1 admits. The distinction is not
      *> decorative: r1 admits numeric-EDITED precisely because §2023:8.5.2.1 Table 2 also puts a display
      *> numeric-edited item in CLASS alphanumeric, so a screen written on CLASS instead of CATEGORY would
      *> have to accept this item to keep accepting `$**,**9.99` (which
      *> conformance:cases/15.43.4-Returned-value-rules/l1_highest_algebraic_note_table requires it to accept).
      *>
      *> The rule's other two conjuncts are pinned separately, since they fail for different reasons: a
      *> non-data-item argument by conformance:cases/15.43.3-Argument-rules/l1-highest-algebraic-literal, and the function
      *> exclusion by conformance:cases/15.43.3-Argument-rules/l1-highest-algebraic-intrinsic-arg (intrinsic) and
      *> conformance:cases/15.43.3-Argument-rules/algebraic-udf-argument (user-defined).
      *> Expected: COBOL1516, the algebraic-family argument diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1HACAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "0999".
       01 R    PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION HIGHEST-ALGEBRAIC(WS-X).
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: l1-highest-algebraic-intrinsic-arg
*> rules: [AR-15.43.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.43.3 AR1 — "... and shall not be an INTEGER FUNCTION or NUMERIC FUNCTION."
      *>
      *> THE EXCLUSION CONJUNCT, written for an INTRINSIC function — the shape the rule's own words name.
      *> conformance:cases/15.43.3-Argument-rules/algebraic-udf-argument already covers a USER-DEFINED function result; this is
      *> the other arm, and the two reach the argument through different bindings, so one of them holding is
      *> no evidence about the other. FUNCTION INTEGER is an integer function by §2023:15.44.1 ("The type of this
      *> function is integer"), so `FUNCTION HIGHEST-ALGEBRAIC(FUNCTION INTEGER(N))` violates r1 outright.
      *>
      *> ⛔ THE INNER CALL IS DELIBERATELY LEGAL ON ITS OWN. N is PIC S9(4)V99, a numeric data item, so
      *> FUNCTION INTEGER(N) satisfies §2023:15.44.3 AR1 and the ONLY rule this program breaks is §2023:15.43.3 AR1 —
      *> a rejection that came from the inner call would be the right error for the wrong reason.
      *> The exclusion has to be written down separately from the category test because §2023:8.5.2.12 gives
      *> function results a category too, so "category numeric" alone would admit this.
      *> Expected: COBOL1516, the algebraic-family argument diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1HAFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4)V99 VALUE 12.75.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R =
               FUNCTION HIGHEST-ALGEBRAIC(FUNCTION INTEGER(N)).
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: l1-highest-algebraic-literal
*> rules: [AR-15.43.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.43.3 AR1 — "Argument-1 shall be a DATA ITEM of category numeric or numeric-edited ..."
      *>
      *> THE DATA-ITEM CONJUNCT. A numeric literal is of category numeric (§2023:8.3.3, §2023:8.5.2.1's closing "The
      *> class and category of a literal are defined in 8.3.3"), so a screen written on CATEGORY ALONE lets
      *> it through — and then §2023:15.43.4 RV2 has nothing to compute: "the positive algebraic value of greatest
      *> finite magnitude that may be represented in ARGUMENT-1" is a property of a data description entry,
      *> and a literal has none. Folding 999 to 999 would look plausible and be meaningless, which is the
      *> failure mode this fixture exists to make loud.
      *>
      *> The sibling conjuncts: category, by conformance:cases/15.43.3-Argument-rules/l1-highest-algebraic-category; the function
      *> exclusion, by conformance:cases/15.43.3-Argument-rules/l1-highest-algebraic-intrinsic-arg and
      *> conformance:cases/15.43.3-Argument-rules/algebraic-udf-argument.
      *> Expected: COBOL1516, the algebraic-family argument diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1HALIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION HIGHEST-ALGEBRAIC(999).
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: pb4712-highest-algebraic-parenthesized-counter-register
*> rules: [AR-15.43.3-1]
*> portable: unverified
*>---
      *> PB4712 review R1-1 - the counter-register twin of the parenthesized function-identifier refusals. LINAGE-COUNTER written
      *> bare "references a temporary unsigned integer data item" (8.4.3.14.4 r1), so FUNCTION HIGHEST-ALGEBRAIC (15.43.3 r1, "a data item of category numeric") admits it (pb1153_counter_register_*).
      *> Enclosed in parentheses it is "an arithmetic expression enclosed in parentheses" (8.8.1.1), the same as (I2), which is
      *> refused: the expression binder drops the parentheses, and the argument screens read the bound tree, which is the register's.
      *> Expected: COBOL1516.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGHIGHALGPARENCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4712-counter.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       WORKING-STORAGE SECTION.
       01 I2    PIC S9(4) VALUE -7.
       01 X9    PIC X(9) VALUE "ABC".
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION HIGHEST-ALGEBRAIC((LINAGE-COUNTER)).
           STOP RUN.
*>--- test
*> id: l1-highest-algebraic-standard-binary-usage
*> rules: [AR-15.43.3-2]
*> portable: unverified
*>---
      *> ISO §2023:15.43.3 AR2 — "If standard-decimal arithmetic is in effect, argument-1 shall not be a data item
      *> whose data description entry specifies a standard binary floating-point usage."
      *> (cite.py --check 15.43.3 "If standard-decimal arithmetic is in effect, argument-1 shall not be a
      *> data item whose data description entry specifies a standard binary floating-point usage" -> OK,
      *> §2023:15.43.3 rule 2.)
      *>
      *> BOTH HALVES OF THE ANTECEDENT ARE WRITTEN HERE, EXPLICITLY. "Standard-decimal arithmetic is in
      *> effect" because the OPTIONS paragraph says ARITHMETIC IS STANDARD-DECIMAL (§2023:11.9.5). "A standard
      *> binary floating-point usage" is §2023:3.166's defined term — "usages float-binary-32, float-binary-64,
      *> and float-binary-128" — so USAGE FLOAT-BINARY-64 is one, and COMP-1 / COMP-2 / FLOAT-SHORT /
      *> FLOAT-LONG / FLOAT-EXTENDED are NOT. That distinction is the whole point of the fixture: the guard
      *> that stood before kb/Work R10 + PB122 rejected every float under every mode and told the user, in
      *> the diagnostic text, that COMP-2 was "barred by rule 2 under STANDARD-DECIMAL" — a false statement
      *> of this rule shipped in a user-visible message.
      *>
      *> BOTH EDITIONS ARE REACHABLE. ARITHMETIC IS STANDARD-DECIMAL (§2023:11.9.5 / §2023:8.8.1.5) and the §2023:3.166
      *> usages (§2023:13.18.60.4 GR14-GR16) are both COBOL-2014 additions, so the rule as worded cannot be
      *> evaluated at COBOL-2002 at all and the header names 2014 and 2023 only.
      *>
      *> THE ADMIT ARM IS conformance:cases/15.43.3-Argument-rules/l1_algebraic_standard_binary_usage_mode_bar — the same USAGE
      *> FLOAT-BINARY-32/-64 items under NATIVE arithmetic, where r2's antecedent is false and the reference
      *> must return a value. A screen that ignored the mode would fail that fixture; one that ignored the
      *> usage family would fail conformance:cases/15.43.3-Argument-rules/pb122_smallest_algebraic_float, whose COMP-1/COMP-2
      *> arguments run under STANDARD-DECIMAL.
      *> Expected: COBOL1516, the algebraic-family argument diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1HASB.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FB64 USAGE FLOAT-BINARY-64.
       01 R    PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION HIGHEST-ALGEBRAIC(FB64).
           DISPLAY R.
           STOP RUN.
       END PROGRAM NEGL1HASB.
*>--- test
*> id: l1_algebraic_standard_binary_usage_mode_bar
*> rules: [AR-15.43.3-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:15.43.3 AR2 — the ADMIT arm of HIGHEST-ALGEBRAIC's standard-binary usage bar.
      *> "If standard-decimal arithmetic is in effect, argument-1 shall not be a data item whose data
      *> description entry specifies a standard binary floating-point usage."
      *> (cite.py --check 15.43.3 "If standard-decimal arithmetic is in effect, argument-1 shall not be a
      *> data item whose data description entry specifies a standard binary floating-point usage" -> OK,
      *> §2023:15.43.3 rule 2.)
      *>
      *> ⛔ THE RULE IS CONDITIONAL ON THE ARITHMETIC MODE, AND THIS IS THE ARM THAT PROVES IT. NATIVE
      *> arithmetic is in effect here — there is no ARITHMETIC clause, and §2023:11.9.5.2 GR4 says "If the
      *> ARITHMETIC clause is not specified in this source element or a containing source element, it is as
      *> if the ARITHMETIC clause were specified with the NATIVE phrase" — so r2's antecedent is FALSE and a
      *> standard binary floating-point usage is a perfectly legal argument-1. §2023:3.166 names that family
      *> ("usages float-binary-32, float-binary-64, and float-binary-128"), i.e. exactly the USAGE
      *> FLOAT-BINARY-32 / -64 items below (FLOAT-BINARY-128 is Annex A.3 item 17 documented non-support:
      *> .NET has no IEEE 754 binary128 type, so it cannot appear in a corpus program).
      *>
      *> WHY THE ADMIT ARM NEEDS ITS OWN FIXTURE. The guard this row is about was once a BLANKET refusal of
      *> every float for all three algebraic functions, and its own diagnostic asserted that COMP-1/COMP-2
      *> are "barred by rule 2 under STANDARD-DECIMAL" — false twice over, since neither is a §2023:3.166 usage
      *> and the mode was never consulted. A screen that rejected here would be indistinguishable, from the
      *> reject fixture alone, from one that reads the mode correctly. The pair is the measurement:
      *> conformance:cases/15.43.3-Argument-rules/l1-highest-algebraic-standard-binary-usage writes the SAME USAGE under
      *> ARITHMETIC IS STANDARD-DECIMAL and requires COBOL1516; this program writes it under native and
      *> requires a value. conformance:cases/15.43.3-Argument-rules/pb122_smallest_algebraic_float holds the third cell of the same
      *> table — a NON-§2023:3.166 float (COMP-1 / COMP-2) under STANDARD-DECIMAL, which r2 also admits.
      *>
      *> The bounds are derived from §2023:15.43.4 RV2 ("The value returned is equal to the positive algebraic
      *> value of greatest finite magnitude that may be represented in argument-1") with §2023:13.18.60.4 GR14
      *> and GR15 pinning the two usages: GR14 makes FLOAT-BINARY-32 "a floating-point data item in 32-bit
      *> basic binary interchange format (binary32) as specified in ISO/IEC 60559:2020, 3.4" and GR15 says
      *> the same of FLOAT-BINARY-64 and binary64 — these are the usages the STANDARD pins, unlike
      *> FLOAT-SHORT/-LONG, whose representation GR13 and GR21 leave to the implementor.
      *> They are stated at SEVEN significant digits, which
      *> is the CARRIER-identifying grain: no other carrier this compiler offers has a maximum in either
      *> interval. They deliberately do not pin the last digit — the exact decimal the fold emits is the
      *> carrier's round-trip form (3.4028235E+38 for binary32, whose true maximum is
      *> 3.40282346638528859811704...E+38), which is RV-15.43.4-2's subject and not this rule's.
      *>   N32  binary32's greatest finite value: 3.402823E+38 < x < 3.402824E+38.
      *>   N64  binary64's is 1.7976931348623157E+308. The upper bound is stated on a DIVIDED value
      *>        (x / 1.0E+300 < 1.7976932E+8) because writing 1.7976932E+308 as a literal names a number
      *>        binary64 cannot hold — a property of the probe, not of the answer.
      *>   L32  §2023:15.58.4 RV2 — "The value returned is equal to the lowest finite algebraic value that may be
      *>        represented in argument-1" — which for a signed binary format is the negation. The sibling is
      *>        here because all three functions share ONE mode-aware path, so a mode misread moves this
      *>        line too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1HASD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FB32 USAGE FLOAT-BINARY-32.
       01 FB64 USAGE FLOAT-BINARY-64.
       01 SCALED USAGE COMP-2.
       PROCEDURE DIVISION.
       MAIN.
           IF FUNCTION HIGHEST-ALGEBRAIC(FB32) > 3.402823E+38
              AND FUNCTION HIGHEST-ALGEBRAIC(FB32) < 3.402824E+38
               DISPLAY "N32 OK" ELSE DISPLAY "N32 BAD" END-IF
           COMPUTE SCALED = FUNCTION HIGHEST-ALGEBRAIC(FB64) / 1.0E+300
           IF SCALED > 1.7976931E+8 AND SCALED < 1.7976932E+8
               DISPLAY "N64 OK" ELSE DISPLAY "N64 BAD" END-IF
           IF FUNCTION LOWEST-ALGEBRAIC(FB32) < -3.402823E+38
              AND FUNCTION LOWEST-ALGEBRAIC(FB32) > -3.402824E+38
               DISPLAY "L32 OK" ELSE DISPLAY "L32 BAD" END-IF
           GOBACK.
       END PROGRAM L1HASD.
*>--- test
*> id: pb122_smallest_algebraic_float
*> rules: [AR-15.43.3-2, AR-15.83.3-4, RV-15.83.4-1, RV-15.83.4-2, DOC-A.1-180]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB122 — SMALLEST-ALGEBRAIC of a native floating-point item under STANDARD-DECIMAL
      *> arithmetic. ISO 15.83.3 r2 bars only the STANDARD BINARY usages (3.166: FLOAT-BINARY-*) under this
      *> mode; a native COMP-1/COMP-2 argument-1 is LEGAL source, and the old blanket refusal (licensed only
      *> by r4's NATIVE latitude) was an over-rejection here. 15.83.1/15.83.4 r2: the value is the smallest
      *> algebraic difference between two values the item can represent — the carrier's smallest positive
      *> subnormal (binary64 2^-1074 ~ 4.94E-324; binary32 2^-149 ~ 1.4013E-45), folded at full decimal128
      *> precision. The comparisons run in decimal128 (standard-decimal mode), so the bounds pin the fold's
      *> actual magnitude; 15.83.4 r1's IN-ARITHMETIC-RANGE screen passes (both extremes lie inside the
      *> SDIDI's range). HIGHEST/LOWEST on the same items guard the R10 arms beside the new one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB122SF.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE COMP-2.
       01 S USAGE COMP-1.
       PROCEDURE DIVISION.
       MAIN.
           IF FUNCTION SMALLEST-ALGEBRAIC(D) > 0
              AND FUNCTION SMALLEST-ALGEBRAIC(D) < 5.0E-324
               DISPLAY "D64 OK" ELSE DISPLAY "D64 BAD" END-IF
           IF FUNCTION SMALLEST-ALGEBRAIC(S) > 1.4E-45
              AND FUNCTION SMALLEST-ALGEBRAIC(S) < 1.41E-45
               DISPLAY "S32 OK" ELSE DISPLAY "S32 BAD" END-IF
           IF FUNCTION HIGHEST-ALGEBRAIC(S) > 3.4E+38
              AND FUNCTION HIGHEST-ALGEBRAIC(S) < 3.5E+38
               DISPLAY "HI OK" ELSE DISPLAY "HI BAD" END-IF
           IF FUNCTION LOWEST-ALGEBRAIC(D) < -1.79E+308
               DISPLAY "LO OK" ELSE DISPLAY "LO BAD" END-IF
           GOBACK.
END PROGRAM PB122SF.
