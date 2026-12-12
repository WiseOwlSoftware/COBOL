*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb58-testdate-frac
*> rules: [AR-15.90.3-1]
*> portable: unverified
*>---
      *> PB58 - the argument-screen predicate the class column could not carry. ISO 15.90.3 r1: "Argument-1 shall be an integer" - a scaled item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGTESTDATEFRAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "A".
       01 N9    PIC 9(3) VALUE 5.
       01 N9V   PIC 9(3)V99 VALUE 5.5.
       01 S9    PIC S9(3) VALUE 5.
       01 C9    PIC 9(3) COMP VALUE 5.
       01 NAT   PIC N(2) VALUE N"AB".
       01 R     PIC S9(9)V99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 TDEF  TYPEDEF STRONG.
          05 TF PIC X(2).
       01 SG    TYPE TDEF.
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION TEST-DATE-YYYYMMDD(N9V).
           STOP RUN.
*>--- test
*> id: pb248-integer-expr-float-term
*> rules: [AR-15.90.3-1, AR-15.91.3-1]
*> portable: unverified
*>---
*> kb/Work PB248 - THE THIRD SITE, and the one the note did not name: the same missing "fixed-point"
*> conjunct disarmed the EXPRESSION half of 15.3 type 6 as well as its bare-operand half. The
*> always-integral screen walks the additive spine and accumulates each non-integral term's signed leaf
*> count; it recognized a scale>0 PICTURE item and nothing else, so a floating-point term slid through
*> `FUNCTION CHAR(WS-F + 1)` exactly as the bare item slid through `FUNCTION CHAR(WS-F)`.
*> THE WITNESS. 15.3 type 6 admits an arithmetic expression "only when it ALWAYS results in an integer
*> value". For a net additive coefficient c /= 0 over a floating-point leaf, hold every other leaf at zero
*> and value the leaf at 10^-k with 10^k > |c|: c x 10^-k is not an integer. No granularity test applies -
*> a floating-point item's value set is finer than any decimal granularity (14.6.8.3) - and applying the
*> fixed-point one would DISARM the arm, because a floating-point profile carries Scale 0 and |c| mod 10^0
*> is zero for every c.
*> FAIL-OPEN IS PRESERVED: `WS-F - WS-F` and `WS-F - (WS-F * 1)` net to zero and stay legal; the sibling
*> positive control pb248-integer-arg-float-literal-integral pins that half.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB248FLOATTERM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-F USAGE COMP-1.
01 R PIC 9(3).
PROCEDURE DIVISION.
MAIN.
    MOVE 64.5 TO WS-F.
    COMPUTE R = FUNCTION ORD(FUNCTION CHAR(WS-F + 1)).
    STOP RUN.
*>--- test
*> id: pb248-integer-arg-float-item
*> rules: [AR-15.90.3-1, AR-15.91.3-1, AR-15.100.3-1, AR-15.100.3-2, AR-15.100.3-4]
*> portable: unverified
*>---
*> kb/Work PB248 - THE 'i' (ISO 15.3 type 6) SCREEN HAD NO FLOATING-POINT ARM.
*> THE GOVERNING TEXT IS 15.3 TYPE 6 ITSELF, and the argument is PB40's applied to the arm PB40's own
*> primitive could not see. Type 6 admits exactly two things: "an arithmetic expression that will ALWAYS
*> result in an integer value OR an integer data item". A floating-point item is neither. It is not an
*> always-integral arithmetic expression, because 14.6.8.3 sets a floating-point item's content to "the
*> algebraic value of the sending operand" - its DECLARED value set contains non-integers, so no reference
*> to it is provably integral. That a run happens to store 7.0 in it is the same irrelevance as a PIC 9V9
*> happening to hold 7.0, which the scale arm has rejected since PB40. IT IS A TYPE TEST, NOT A VALUE TEST.
*> 5.5 2)b)2. CORROBORATES AND DOES NOT GOVERN: it defines the term for an identifier operand as "a
*> FIXED-POINT numeric data item ... whose description does not include any digit positions to the right of
*> the radix point" - this arm and the scale arm in one sentence - but 5.5 2) scopes itself to "a syntax
*> rule", and 5.3.1 says "Except for intrinsic functions, rules are categorized as syntax rules and general
*> rules. Intrinsic functions have argument rules and returned value rules INSTEAD".
*> WHY IT WAS INVISIBLE: a floating-point item (14.6.8.3 - "a data item described with the FLOAT-SHORT usage,
*> the FLOAT-LONG usage, the FLOAT-EXTENDED usage, or any standard floating-point usage", plus the COMP-1 /
*> COMP-2 synonyms) is PICTURE-less, so its synthesized profile carries Scale 0 and a scale-only test admits
*> it. Nothing consulted the float flag here.
*> WHAT IT DID: FUNCTION TEST-DATE-YYYYMMDD over a COMP-2 holding 20240229.9 compiled clean, was truncated at
*> the runtime seam and answered 0 - "the date is valid" - on an argument that is not a date at all.
*> CHAR (15.15.3 r1) is the 85-and-later type-6 witness used here.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB248FLOATITEM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-F USAGE COMP-2.
01 R PIC 9(3).
PROCEDURE DIVISION.
MAIN.
    MOVE 65.5 TO WS-F.
    COMPUTE R = FUNCTION ORD(FUNCTION CHAR(WS-F)).
    STOP RUN.
*>--- test
*> id: pb248-integer-arg-float-literal
*> rules: [AR-15.90.3-1, AR-15.91.3-1, AR-15.100.3-2]
*> portable: unverified
*>---
*> kb/Work PB248 - THE SECOND HALF: the LITERAL arm of the 15.3 type-6 screen was disarmed for every
*> floating-point literal. It opened `if (text.Contains('E')) return false;` with the in-code justification
*> "an E-form literal is left to the runtime", and the grammar admits one directly in a FUNCTION-argument
*> region, so FUNCTION TEST-DATE-YYYYMMDD(2.02402299E7) reached the runtime, was truncated to 20240229, and
*> answered "valid date".
*> THE RULE. 15.3 type 6 governs (5.3.1: an intrinsic function has ARGUMENT rules "instead" of syntax
*> rules, so 5.5 - scoped to "a syntax rule" - corroborates here rather than governs; it says the same
*> thing at 2)a), pointing a literal operand at 8.3.3.3.2, whose closing sentence is "An integer literal is
*> a fixed-point numeric literal that contains no decimal point", which no 8.3.3.3.3 floating-point literal
*> can be). Type 6's alternatives are "an integer data item" - which a literal is not - and "an arithmetic
*> integer value", and 8.8.1.1 makes a numeric literal an arithmetic expression, so the question the screen
*> must ask of a literal is about its VALUE, exactly as it already did for the fixed-point form ("1.0" is
*> admitted, "1.5" is not). 8.3.3.3.3 GR5 gives that value: "the algebraic product of the value of its
*> significand and the quantity derived by raising ten to the power of the exponent".
*> DERIVATION OF THIS FIXTURE'S EXPECTED VERDICT: 6.5E1 = 6.5 x 10^1 = 65.0 -> integral -> ADMITTED (it is
*> the sibling positive control, pb248-integer-arg-float-literal-integral). 6.55E1 = 65.5 -> NOT integral ->
*> REJECTED, which is what this program writes.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB248FLOATLIT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9(3).
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = FUNCTION ORD(FUNCTION CHAR(6.55E1)).
    STOP RUN.
