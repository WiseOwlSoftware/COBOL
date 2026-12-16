# PHASE-11 — Verified spec anchors for the intrinsic families (retained reference)

> **Reference: verified spec anchors for the PHASE-11 intrinsic families.** Each section holds the
> exact ISO/IEC 1989:2023 §/GR/SR anchors as `specs/ISO_COBOL_2023.md` numbers them (with line numbers),
> the semantics, and hand-derived expected values with rule citations. It is a spec-to-code traceability
> record for these functions; the current design lives in the design-doc corpus. Spec line numbers drift:
> re-Grep before relying on one.

## `spec:boolean` — BOOLEAN-OF-INTEGER §2023:15.13 / INTEGER-OF-BOOLEAN §2023:15.45

### Sections found

| § | Title | spec line |
|---|---|---|
| 15.13 | BOOLEAN-OF-INTEGER function | 34594 |
| 15.13.1 | General | 34597 |
| 15.13.2 | General format | 34604 |
| 15.13.3 | Arguments rules | 34609 |
| 15.13.4 | Returned value rule | 34616 |
| 15.45 | INTEGER-OF-BOOLEAN function | 36245 |
| 15.45.1 | General | 36248 |
| 15.45.2 | General format | 36255 |
| 15.45.3 | Argument rule | 36260 |
| 15.45.4 | Returned value rule | 36265 |
| 15.2 | Types of functions (item 2: Boolean functions = class/category boolean, implicit usage bit; item 5: Integer functions) | 33688 |
| 15.3 | Arguments (types-of-argument list; the EC-ARGUMENT-FUNCTION paragraph is at line 33761) | 33707 |
| 15.4 | Returned values (implementor max returned-value length -> EC-ARGUMENT-FUNCTION) | 34000 |
| 8.3.3.4 | Boolean literals (B"..."/B'...' and BX"..." hex form) | 6082 |
| 8.5.2.5 | Boolean category (includes 'A boolean function') | 8482 |
| 14.6.8.6 | Receiving data items of category boolean (MOVE: left-aligned, zero fill/truncation to the RIGHT) | 24304 |
| 14.9.11.4 GR1 | DISPLAY statement: device conversion is implementor-defined | 26893 |
| 8.8.4.7.4 GR1a | Simple sign condition: POSITIVE true iff value > 0 | 10056 |
| Table (EC list) | EC-ARGUMENT-FUNCTION | Fatal | Function argument error | 24636 |
| D.10 (Annex) | Boolean support and bit manipulation — worked BOOLEAN-OF-INTEGER(integer-item,6)/INTEGER-OF-BOOLEAN example with 544 -> 32 | 44633 |

### Semantics

## §2023:15.13 BOOLEAN-OF-INTEGER (spec file E:/COBOL/specs/ISO_COBOL_2023.md, line 34594)

General (15.13.1): "The BOOLEAN-OF-INTEGER function returns a boolean item of usage bit representing the binary value of argument-1. Argument-2 specifies the length of the boolean data item that is returned. The function type is boolean." Per §2023:15.2 GR2, a boolean function is "of the class and category boolean" with "implicit usage bit".

Format (15.13.2): `FUNCTION BOOLEAN-OF-INTEGER ( argument-1 argument-2 )` — no comma in the general format; the comma is an optional COBOL separator (the Annex D.10 example writes `( integer-item , 6)`).

Arguments rules (15.13.3): "1) Argument-1 shall be a positive integer. 2) Argument-2 shall be a positive nonzero integer." Both are Integer-type arguments per §2023:15.3 AR6 ("An arithmetic expression that will always result in an integer value or an integer data item... The value of the arithmetic expression, including operational sign, is used"). Note argument-2 is a plain integer VALUE (the requested bit length), NOT a data item/length reference. See gotcha on whether arg-1 'positive' admits zero.

Returned value rule (15.13.4, rule 1, verbatim): "The returned value is a boolean item of usage bit that has the same bit configuration as the binary representation of the value of argument-1, where the rightmost boolean position is the low-order binary digit. The boolean value is zero-filled or truncated on the left, if necessary, in order to return a boolean item whose length is specified by argument-2 in terms of boolean positions." NOTE: "Binary representation is a mathematical concept. It is not required that this representation be the same as a COBOL representation." So the result is exactly (argument-1 mod 2^argument-2) written MSB-first in argument-2 bit positions — the plan's MSB-first/unsigned-binary assumption is VERIFIED, with the addition that left truncation (arg-1 too big for arg-2 bits) is NORMAL, not an error (Annex D.10 comment: "the function returns the low order 6 bits").

## §2023:15.45 INTEGER-OF-BOOLEAN (line 36245)

General (15.45.1): "returns the numeric value of the boolean string in argument-1. The function type is integer" (§2023:15.2 GR5: integer function = class/category numeric, operational sign, no fraction digits).

Format (15.45.2): `FUNCTION INTEGER-OF-BOOLEAN ( argument-1 )`.

Argument rule (15.45.3): "1) Argument-1 shall be of class boolean." Per §2023:15.3 AR3 (Boolean argument): "A bit group item, a boolean expression or literal, or an elementary boolean data item shall be specified. The size associated with the argument may be used in determining the value of the function." So literals (B"..."/BX"...") and reference-modified bit items are valid arguments.

Returned value rule (15.45.4, rule 1, verbatim): "a) Argument-1 is assigned to a temporary boolean data item of usage bit described with the same number of boolean positions as argument-1. b) The unsigned binary value represented by the same bit configuration as the bit configuration of that temporary boolean data item is determined. [NOTE: mathematical concept] c) The numeric value determined in subrule 1b is the returned value." So: unsigned, MSB-first interpretation of the whole bit string — the plan's assumption is VERIFIED. The informative summary table (line 34226) paraphrases it as "The numeric value of a BINARY-DOUBLE item whose bit configuration is the same as argument-1, right-justified" — informative only, but hints the practical result width is 64-bit unsigned.

## Error / EC conditions

Neither §2023:15.13 nor §2023:15.45 has function-local EC rules. The EC machinery is entirely the general §2023:15.3 paragraph (line 33761, verbatim): "The rules for a function may place constraints on the permissible values for arguments... If the evaluation of an argument results in an incorrect value for that argument or for the returned value according to the rules specified in the function definition and no exception condition was raised during item identification or expression evaluation, the EC-ARGUMENT-FUNCTION exception condition is set to exist. If an exception condition is raised during item identification or expression evaluation, that exception condition is raised, not EC-ARGUMENT-FUNCTION. If the EC-ARGUMENT-FUNCTION exception condition is set to exist and checking for EC-ARGUMENT-FUNCTION is not enabled, the implementor defines the result of the function reference." EC-ARGUMENT-FUNCTION is FATAL (EC table, line 24636). Implementor-defined item 90 (line 39483) covers the checking-disabled result. Concretely: argument-1 negative (and arguably zero — see gotcha), or argument-2 <= 0, sets EC-ARGUMENT-FUNCTION. Additionally §2023:15.4 (line 34002): "If the length of the returned value exceeds the maximum length specified by the implementor for a returned value, an EC-ARGUMENT-FUNCTION exception condition is set to exist" — the hook for an absurdly large argument-2.

## §8 boolean literals and category (for goldens)

§2023:8.3.3.4: Format 1 `B"[boolean-character-1]..."` or B'...' where each character shall be '0' or '1' (SR2); Format 2 hex `BX"..."`/BX'...' where each hex digit expands per GR5 ('5' is B"0101", 'F' is B"1111", etc.; GR6: runtime value = equivalent B" literal). GR2: "Boolean literals are of the class and category boolean." Max 8191 boolean positions (SR1); BX literals can be zero-length (NOTE after SR3). Boolean data items: PIC 1(n) [USAGE BIT] etc. per §2023:8.5.2.5 (which lists "A boolean function" as category boolean). MOVE into a bit item (§2023:14.6.8.6): "transferred... into the corresponding boolean positions of the receiving data item, with zero fill or truncation to the right" — i.e. LEFT-aligned, opposite end from the function's left-side fill/truncate. DISPLAY of a boolean item is legal (§2023:14.9.11.3 SR1 only excludes message-tag/object/pointer) but GR1 (line 26893) makes the device conversion implementor-defined — we define it (natural rendering: the '0'/'1' characters); a fully spec-pinned alternative golden shape is a boolean relation compare against a B"..." literal (§2023:8.8.4.3 simple boolean condition).

## Annex D.10 worked example (lines 44633-44658, normative-intent illustration)

`01 bit-item PIC 1(8) USAGE BIT.  01 integer-item PIC 9(5) VALUE 544.  01 integer-item-2 PIC 9(3).`
`MOVE FUNCTION BOOLEAN-OF-INTEGER ( integer-item , 6) TO bit-item.` — comment: "the function returns the low order 6 bits of the binary representation of the integer value, and MOVE stores it in bit-item, padding on the right with 0's" (544 = 0b1000100000 -> low 6 bits B"100000"; bit-item becomes B"10000000").
`COMPUTE integer-item-2 = FUNCTION INTEGER-OF-BOOLEAN (bit-item (1:6)).` — comment: "the function returns the numeric value of the leading 6 bits, 32, and COMPUTE puts 032 in integer-item-2."

### Hand-derived expected values (golden material)

| Input | Expected | Rule |
|---|---|---|
| FUNCTION BOOLEAN-OF-INTEGER(5, 8) | B"00000101" (8 boolean positions, usage bit) | §2023:15.13.4 RV1: bit configuration of the binary representation of argument-1, rightmost position = low-order digit, zero-filled on the left to argument-2 positions |
| FUNCTION BOOLEAN-OF-INTEGER(544, 6) | B"100000" (the low-order 6 bits of 0b1000100000; value 32) | §2023:15.13.4 RV1 'truncated on the left, if necessary'; confirmed verbatim by the Annex D.10 example comment 'returns the low order 6 bits' |
| MOVE FUNCTION BOOLEAN-OF-INTEGER(544, 6) TO bit-item (PIC 1(8) USAGE BIT) | bit-item = B"10000000" (left-aligned, right zero-fill) | §2023:14.6.8.6: receiving category-boolean items get 'zero fill or truncation to the right'; Annex D.10 comment 'padding on the right with 0's' |
| FUNCTION BOOLEAN-OF-INTEGER(255, 8) | B"11111111" | §2023:15.13.4 RV1 (exact fit, no fill/truncation) |
| FUNCTION BOOLEAN-OF-INTEGER(256, 8) | B"00000000" (256 mod 2^8 = 0) | §2023:15.13.4 RV1 left truncation |
| FUNCTION BOOLEAN-OF-INTEGER(1, 1) | B"1" | §2023:15.13.4 RV1; §2023:15.13.3 AR2 minimum legal argument-2 = 1 |
| FUNCTION INTEGER-OF-BOOLEAN(B"00000101") | 5 | §2023:15.45.4 rule 1a-c: unsigned binary value of the same bit configuration, same number of boolean positions as argument-1 |
| FUNCTION INTEGER-OF-BOOLEAN(bit-item(1:6)) where bit-item = B"10000000" | 32 (leading 6 bits B"100000") | §2023:15.45.4 RV1 + §2023:15.3 AR3 (ref-modified boolean argument); Annex D.10: 'the numeric value of the leading 6 bits, 32' |
| FUNCTION INTEGER-OF-BOOLEAN(BX"5") | 5 (BX"5" == B"0101") | §2023:8.3.3.4.4 GR5 ('5' is B"0101") + GR6; §2023:15.45.4 RV1 |
| FUNCTION INTEGER-OF-BOOLEAN(B"1111") | 15 | §2023:15.45.4 RV1 |
| FUNCTION INTEGER-OF-BOOLEAN(FUNCTION BOOLEAN-OF-INTEGER(200, 8)) | 200 (round-trip identity for 0 <= n < 2^k) | §2023:15.13.4 RV1 composed with §2023:15.45.4 RV1 (both unsigned, MSB-first) |
| FUNCTION BOOLEAN-OF-INTEGER(5, 0) or (5, -1) | EC-ARGUMENT-FUNCTION (fatal) if checking enabled; implementor-defined result otherwise | §2023:15.13.3 AR2 ('positive nonzero integer') violated -> §2023:15.3 line-33761 paragraph; EC table line 24636 (Fatal) |
| FUNCTION BOOLEAN-OF-INTEGER(-1, 8) | EC-ARGUMENT-FUNCTION (fatal) if checking enabled; implementor-defined result otherwise | §2023:15.13.3 AR1 ('positive integer') violated -> §2023:15.3 line-33761 paragraph |

### ⚠ Gotchas

- AMBIGUITY ON ZERO for BOOLEAN-OF-INTEGER argument-1: rule 1 says 'a positive integer' while the ADJACENT rule 2 says 'a positive nonzero integer'. Under the sign-condition definition (§2023:8.8.4.7.4 GR1a: POSITIVE true iff value > 0) zero is NOT positive, making BOOLEAN-OF-INTEGER(0, n) an argument-rule violation -> EC-ARGUMENT-FUNCTION; but the intra-section contrast with 'positive nonzero' (which would be redundant otherwise) plus the informal 'unsigned/binary value' framing strongly suggests the drafters meant arg-1 to admit 0 and only arg-2 to exclude it. Comparable rules elsewhere use explicit 'greater than or equal to zero' (§2023:15.9.3 AR2) when zero is intended. RECOMMENDATION: accept 0 (returns all-zero bits) — with checking enabled this is the risky leg only under the strictest reading; do NOT raise EC for 0, do raise it for negatives. The plan's word 'unsigned' is not in the spec text; the spec's constraint is 'positive'.
- The plan's phrase 'the unsigned binary representation of argument-1' is incomplete: §2023:15.13.4 RV1 explicitly ZERO-FILLS OR TRUNCATES ON THE LEFT to argument-2 positions — i.e. the result is argument-1 mod 2^argument-2, and overflow of argument-2 bits is NORMAL (no EC). Annex D.10 (544 -> low 6 bits) confirms.
- Argument-2 is an Integer-type argument (§2023:15.3 AR6) — a plain integer VALUE giving the result length in boolean positions; it must be >= 1 ('positive nonzero'). There is no upper bound in §2023:15.13; the only cap is §2023:15.4's implementor-defined max returned-value length (exceeding it -> EC-ARGUMENT-FUNCTION). Pick and document an implementor max (the boolean-literal max of 8191 positions, §2023:8.3.3.4.3 SR1, is a natural choice).
- Neither §2023:15.13 nor §2023:15.45 defines any function-specific EC rule — ALL argument-violation behavior routes through the general §2023:15.3 paragraph (line 33761): EC-ARGUMENT-FUNCTION (Fatal) only if no exception arose during item identification/expression evaluation; with checking disabled the function result is implementor-defined (implementor item 90, line 39483).
- The §15 summary table row for INTEGER-OF-BOOLEAN (line 34226) says 'numeric value of a BINARY-DOUBLE item... right-justified' — that 64-bit framing is the informative table only; §2023:15.45.4 itself sizes the temporary item to argument-1's length with NO 64-bit cap. A boolean argument longer than 64 bits (legal: PIC 1(100) USAGE BIT, or literals up to 8191 positions) overflows uint64 — decide a policy (EC-ARGUMENT-FUNCTION via the §2023:15.4 max-returned-length hook, or wider arithmetic) and document it.
- Zero-length boolean argument to INTEGER-OF-BOOLEAN is not addressed by §2023:15.45 (hex-boolean literals CAN be zero-length, §2023:8.3.3.4.3 NOTE after SR3). No explicit rule exists; value 0 is the natural reading of 'unsigned binary value' of an empty configuration, but flag it as an undefined edge.
- DISPLAY of a boolean/bit item: legal (§2023:14.9.11.3 SR1 excludes only message-tag/object/pointer) but the conversion to the device is IMPLEMENTOR-DEFINED (§2023:14.9.11.4 GR1) — the spec does NOT mandate '0'/'1' character rendering; our compiler defines it. A fully spec-pinned golden alternative: IF FUNCTION BOOLEAN-OF-INTEGER(5, 8) = B"00000101" (boolean relation, §2023:8.8.4.3).
- MOVE into a bit item fills/truncates on the RIGHT (§2023:14.6.8.6) — the OPPOSITE end from BOOLEAN-OF-INTEGER's left fill/truncate. A golden that MOVEs a shorter function result into a longer PIC 1(n) item (the Annex 544/6 -> PIC 1(8) case, giving B"10000000") catches conflation of the two.
- General format has NO comma between argument-1 and argument-2 (`( argument-1 argument-2 )`); the comma is just an optional separator (the Annex example uses one) — the argument-list grammar must accept both.
- Function result types: BOOLEAN-OF-INTEGER is a boolean function -> class/category boolean, IMPLICIT USAGE BIT (§2023:15.2 GR2; §2023:8.5.2.5 GR4 lists 'a boolean function' as category boolean); INTEGER-OF-BOOLEAN is an integer function -> class/category numeric with an operational sign (§2023:15.2 GR5), though its value is always >= 0 by §2023:15.45.4 ('unsigned binary value').
- No contradiction found with the P11 phase doc's core assumptions (MSB-first, arg-2 = bit-position count, unsigned interpretation) — the only corrections are the mod-2^k truncation semantics and the arg-1-zero ambiguity above.

## `spec:byte-length` — BYTE-LENGTH §2023:15.14 (vs LENGTH)

### Sections found

| § | Title | spec line |
|---|---|---|
| §2023:15.14 | BYTE-LENGTH function | 34634 |
| §2023:15.14.1 | General (type = integer) | 34637 |
| §2023:15.14.2 | General format: FUNCTION BYTE-LENGTH ( argument-1 [ PHYSICAL ] ) | 34644 |
| §2023:15.14.3 | Argument rule (exactly ONE rule) | 34649 |
| §2023:15.14.4 | Returned value rules (rules 1–7) | 34654 |
| §2023:15.50 | LENGTH function (NOT §2023:15.49 — that is INTEGER-PART) | 36454 |
| §2023:15.3 | Arguments (general; argument-type taxonomy, variable-length-group restriction, EC-ARGUMENT-FUNCTION) | 33707 |
| §2023:15.4/§2023:15.4.1 | Returned values (temporary elementary data item; native-arithmetic representation implementor-defined) | 34000 |
| §2023:15.6 Table 21 | BYTE-LENGTH row: 'Alph1 or Anum1 or Bool1 or Ind1 or Nat1 or Num1 or Obj 1 or Ptr1 or Type1, Key2' | 34171 |
| §2023:13.18.60 | USAGE clause (GR4 BINARY, GR6 COMPUTATIONAL, GR7 DISPLAY, GR8 NATIONAL, GR11 PACKED-DECIMAL, GR12 BINARY-CHAR/SHORT/LONG/DOUBLE, GR14–18 FLOAT-*) | 22636 |
| §2023:8.1.2 | Computer's coded character set (byte-uniformity rules 1–3; bits-per-byte implementor-specified) | 5057 |
| §2023:3.27 | Definition of 'byte' (smallest addressable character unit) | 1548 |
| §2023:13.10 | Constant entry — CONSTANT AS BYTE-LENGTH OF data-name-1 (GR5: ODO group uses MAXIMUM size) | 16790 |
| §2023:8.4.3.2 | Function-identifier (GR1 temp elementary data item; GR2 argument may itself be a function-identifier) | 6881 |
| §2023:8.4.3.3 | Reference-modification (defines a unique data item) | 7023 |
| §2023:13.18.38 | OCCURS clause GR8 (sending = current DEPENDING value; receiving = maximum length) | 19820 |

### Semantics

=== §2023:15.14 BYTE-LENGTH (spec file E:/COBOL/specs/ISO_COBOL_2023.md, line 34634) ===

GENERAL (§2023:15.14.1): "The BYTE-LENGTH function returns an integer equal to the length of the argument in bytes. The type of the function is integer."

FORMAT (§2023:15.14.2): FUNCTION BYTE-LENGTH ( argument-1 [ PHYSICAL ] )  — PHYSICAL is the 'Key2' keyword in Table 21.

ARGUMENT RULE (§2023:15.14.3, single rule): "1) Argument-1 shall be an alphanumeric or national literal, a based entry, a type-name, or a data item of any class or category."
- GROUP: YES — a group item is "a data item of any class or category"; returned-value rules 2, 6, 7 explicitly address occurs-depending and variable-length groups. Variable-length groups are permitted precisely because rules 6/7 name them (per §2023:15.3: "A variable-length group shall be referenced as an argument to a function only when explicitly permitted in the function definition").
- LITERAL: ONLY alphanumeric or national literals. Numeric literals and boolean literals are NOT permitted (contrast LENGTH, which adds boolean literals).
- FUNCTION REFERENCE: YES, indirectly — §2023:8.4.3.2.4 GR1: "A function-identifier references a temporary data item ... the temporary data item is an elementary data item whose description and category are specified by the definition of that intrinsic function"; GR2: "An argument being evaluated may itself be a function-identifier". The temporary item is a data item, satisfying §2023:15.14.3 rule 1. CAVEAT: for numeric/integer functions under native arithmetic, §2023:15.4.1 says "the characteristics and representation of the returned value are defined by the implementor" — so BYTE-LENGTH of a numeric function reference is implementor-defined.
- REFERENCE-MODIFIED: YES — §2023:8.4.3.3.1 "Reference modification defines a unique data item"; §2023:8.4.3.3.3 SR5 "reference modification is allowed anywhere an identifier referencing a data item of class alphanumeric, boolean, or national is permitted". Result = byte length of the ref-mod subset.
- Per Table 21 (line 34171) the argument may be of class Alphabetic/Alphanumeric/Boolean/Index/National/Numeric/Object/Pointer, or a Type-name — i.e., index items, object references, and pointers are legal arguments (their sizes are implementor-defined).
- BASED ENTRY and TYPE-NAME are explicitly legal.

RETURNED VALUE RULES (§2023:15.14.4, rules 1–7, quoted/tight):
1) "The returned value is an integer that is the length of argument-1 in number of bytes."
2) ODO: "If any data description entry subordinate to the data description entry of argument-1 is described with the DEPENDING phrase of the OCCURS clause, then a) if argument-1 is a based entry not associated with actual data or is a type declaration, the length of argument-1 is determined in accordance with the rules of the OCCURS clause for a receiving data item; otherwise b) ... for a sending data item." Per OCCURS §2023:13.18.38.4 GR8b: sending = "only that part of the table area that is specified by the value of the data item referenced by data-name-1 at the start of the operation"; receiving = "the maximum length of the group will be used". So a normal ODO group argument uses the CURRENT DEPENDING value; a based-entry-without-data or type-name uses the MAXIMUM.
3) "The returned value shall include the number of implicit filler positions, if any, in argument-1." (i.e., SYNCHRONIZED/alignment padding counts.)
4) "When argument-1 does not occupy an integral number of bytes, the returned value is rounded to the next larger integer value." (bit items, packed nibbles.)
5) "If argument-1 is a dynamic-length elementary item, the current length of argument-1 in bytes is returned. NOTE Any prefixed fields or delimiter characters are not included in the current length."
6) Variable-length group WITHOUT PHYSICAL: sum of (a) lengths of all subordinate non-variable-length data items, (b) current lengths of all subordinate dynamic-length elementary items, (c) lengths of subordinate dynamic-capacity tables at current capacity (matching fixed-capacity table per 8.5.1.12).
7) Variable-length group WITH PHYSICAL: "the returned value is the length of argument-1 in number of bytes. If argument-1 is not physically located where it is defined, the returned value includes only the length of the implementor-defined pointer. If argument-1 is physically located where it is defined, BYTE-LENGTH returns the same value same value [sic — spec typo] that would be returned had the PHYSICAL argument not been specified."

=== HOW MANY BYTES PER USAGE — ⚠ ALMOST ENTIRELY IMPLEMENTOR-DEFINED ⚠ ===
The spec defines the COUNTING rules but NOT the byte widths; widths come from §2023:13.18.60 USAGE GRs + §2023:8.1.2:
- §2023:3.27: byte = "sequence of bits representing the smallest addressable character unit in the memory of a given computer"; §2023:8.1.2: "The implementor shall specify the number of bits in a byte for each supported computer."
- DISPLAY (§2023:13.18.60.4 GR7): "Each implementor shall specify the size and representation of characters stored for usage DISPLAY." §2023:8.1.2 GR1: byte count per alphanumeric character is uniform across the charset and fixed at compile time.
- NATIONAL (GR8): "National characters shall be represented ... as characters of a uniform size equal to or a multiple of the size of characters in the computer's alphanumeric character set. Each implementor shall specify the size and representation of characters stored for usage NATIONAL." §2023:8.1.2 GR3: national char bytes >= alphanumeric char bytes.
- BINARY (GR4): radix 2; "Each implementor specifies the precise effect ... upon the alignment and representation ... Sufficient computer storage shall be allocated by the implementor to contain the maximum range of values implied by the associated decimal picture character-string." NO byte ladder in ISO — the 2/4/8-byte convention is vendor practice, not spec.
- COMPUTATIONAL/COMP (GR6): "a radix and format specified by the implementor" — fully implementor-defined (need not even be binary).
- PACKED-DECIMAL (GR11): radix 10; "each digit position shall occupy the minimum possible configuration in computer storage"; representation incl. sign implementor-specified; WITH NO SIGN reserves no sign storage. No explicit nibble/byte formula — ceil((digits+1)/2) is convention only.
- BINARY-CHAR/-SHORT/-LONG/-DOUBLE (GR12): defined by MINIMUM RANGES (2**7/2**15/2**31/2**63 signed; 2**8/16/32/64 unsigned); "The implementor may allow a wider range" — byte widths implied (1/2/4/8) but not literally mandated.
- FLOAT-BINARY-32/64/128 (GR14–16): fixed to ISO/IEC 60559:2020 binary32/binary64/binary128 interchange formats → 4/8/16 bytes — these ARE spec-pinned. FLOAT-DECIMAL-16/34 (GR17–18): decimal64/decimal128 → 8/16 bytes, spec-pinned.
- INDEX (GR10), MESSAGE-TAG (GR9), OBJECT REFERENCE, POINTER family: representation/size implementor-specified.

=== CONTRAST WITH FUNCTION LENGTH (§2023:15.50, line 36454 — NOT §2023:15.49) ===
- LENGTH counts POSITIONS, class-dependent (§2023:15.50.1): "in alphanumeric character positions, national character positions, or boolean positions, depending on the class of the argument". Returned-value rules: r1 boolean/bit → boolean positions; r2 national usage → national character positions; r3 everything else → alphanumeric character positions. BYTE-LENGTH always counts BYTES.
- Argument rule difference (§2023:15.50.3 AR1): "an alphanumeric, national, or boolean literal; a data item of any class or category; a based entry; or a type-name" — LENGTH additionally permits a BOOLEAN literal; BYTE-LENGTH does not.
- Same machinery in both: [PHYSICAL] keyword; ODO sending/receiving split (LENGTH r4 = BYTE-LENGTH r2); implicit FILLER included (LENGTH r5 = B-L r3); dynamic-length elementary → "the current length of argument-1 in bytes is returned" (LENGTH r6 uses the SAME 'in bytes' wording — a quirk: LENGTH of a dynamic-length item is defined in bytes, not positions); variable-length-group sum / PHYSICAL legs (LENGTH r7/r8 = B-L r6/r7, with r8 phrased "in number of character positions"); rounding (LENGTH r9 rounds non-integral alphanumeric positions; B-L r4 rounds non-integral bytes).
- Practical divergence: PIC N(3) → LENGTH=3 always; BYTE-LENGTH=3×national-char-size. PIC X(5) → LENGTH=5; BYTE-LENGTH=5×alphanumeric-char-size (equal when char=1 byte). USAGE BIT PIC 1(12) → LENGTH=12 boolean positions; BYTE-LENGTH=2 (12 bits rounded up).

=== RELATED: CONSTANT entry (§2023:13.10) ===
'01 name CONSTANT AS BYTE-LENGTH OF data-name-1.' — §2023:13.10.4 GR5: value "determined as specified in the BYTE-LENGTH intrinsic function with the exception that when data-name-1 is an occurs-depending group item, the maximum size of the data item is used" (compile-time → MAX, unlike the runtime intrinsic's sending-rule). SR10: data-name shall not be ANY LENGTH; SR12: not dynamic-length or variable-length group; SR3: all subscripts shall be literals.

=== EXCEPTIONS ===
§2023:15.3: bad argument value → EC-ARGUMENT-FUNCTION ("If the evaluation of an argument results in an incorrect value ... the EC-ARGUMENT-FUNCTION exception condition is set to exist"; if checking not enabled, "the implementor defines the result of the function reference"). §2023:15.4: returned value longer than the implementor max → EC-ARGUMENT-FUNCTION.

### Hand-derived expected values (golden material)

| Input | Expected | Rule |
|---|---|---|
| BYTE-LENGTH of 01 A PIC X(5) USAGE DISPLAY | 5 * (bytes per alphanumeric character). With the conventional 1-byte alphanumeric coded character set => 5. The per-character byte count is IMPLEMENTOR-specified. | §2023:15.14.4 RV1 + §2023:13.18.60.4 GR7 ('Each implementor shall specify the size ... for usage DISPLAY') + §2023:8.1.2 GR1 (uniform, fixed at compile time) |
| BYTE-LENGTH of 01 B PIC N(3) (usage national) | 3 * (bytes per national character) — IMPLEMENTOR-specified, must be uniform and a multiple of the alphanumeric char size. UTF-16 encoding => 6; UCS-4 => 12. Contrast FUNCTION LENGTH(B) = 3 always. | §2023:15.14.4 RV1 + §2023:13.18.60.4 GR8 + §2023:8.1.2 rules 2–3; contrast §2023:15.50.4 RV2 |
| BYTE-LENGTH of 01 C PIC S9(4) USAGE COMP (or BINARY) | IMPLEMENTOR-DEFINED. The spec mandates only 'sufficient computer storage ... to contain the maximum range of values implied by the associated decimal picture character-string' (±9999). Conventional vendor answer: 2 bytes — but that is convention, not ISO. The compiler must pin and document its own width. | §2023:13.18.60.4 GR4 (BINARY) / GR6 (COMPUTATIONAL: 'a radix and format specified by the implementor') + §2023:15.14.4 RV1 |
| BYTE-LENGTH of 01 D PIC S9(5) USAGE PACKED-DECIMAL (task said 'COMP-3' — not an ISO usage) | IMPLEMENTOR-DEFINED. GR11 requires radix 10 and 'each digit position shall occupy the minimum possible configuration'; sign representation implementor-specified. Conventional packed layout ceil((5+1)/2) = 3 bytes. If the layout yields non-integral bytes, §2023:15.14.4 RV4 rounds UP. | §2023:13.18.60.4 GR11 + §2023:15.14.4 rules 1 and 4 |
| BYTE-LENGTH("ABCDE") (alphanumeric literal) | 5 (5 characters * alphanumeric char size; 1-byte charset => 5). Legal per the argument rule; numeric and boolean literals are ILLEGAL arguments. | §2023:15.14.3 AR1 ('an alphanumeric or national literal') + §2023:15.14.4 RV1 |
| BYTE-LENGTH of a byte-aligned PIC 1(12) USAGE BIT item | 2 (12 bits = 1.5 bytes, rounded to the next larger integer). Contrast FUNCTION LENGTH = 12 boolean positions. | §2023:15.14.4 RV4 ('rounded to the next larger integer value'); contrast §2023:15.50.4 RV1 |
| BYTE-LENGTH(G) where 01 G contains 05 CNT PIC 9(3) DISPLAY and 05 E PIC X(10) OCCURS 1 TO 5 DEPENDING ON CNT, with CNT = 2 at evaluation | 23 (3 + 2*10, 1-byte chars) — a plain data-item argument uses the OCCURS SENDING rules = current DEPENDING value. If G were a based entry not associated with data, or a type-name: 53 (3 + 5*10, receiving rules = maximum). | §2023:15.14.4 rule 2a/2b + §2023:13.18.38.4 GR8b (sending = current value; receiving = maximum length) |
| 01 K CONSTANT AS BYTE-LENGTH OF G. (same G as above) | 53 — the CONSTANT-entry variant uses the MAXIMUM size for an occurs-depending group, diverging from the runtime intrinsic. | §2023:13.10.4 GR5 ('...with the exception that when data-name-1 is an occurs-depending group item, the maximum size of the data item is used') |
| BYTE-LENGTH(X(2:3)) where X is PIC X(10) | 3 (the reference-modified subset is a unique data item of 3 alphanumeric positions; 1-byte chars => 3). | §2023:8.4.3.3.1 + §2023:8.4.3.3.3 SR5 (ref-mod creates a data item, allowed wherever such an identifier is permitted) + §2023:15.14.4 RV1 |
| BYTE-LENGTH of a USAGE FLOAT-BINARY-32 item | 4 — one of the FEW spec-pinned widths (binary32 interchange format per ISO/IEC 60559:2020). FLOAT-BINARY-64 => 8, FLOAT-BINARY-128 => 16, FLOAT-DECIMAL-16 => 8, FLOAT-DECIMAL-34 => 16. | §2023:13.18.60.4 GR14–GR18 + §2023:15.14.4 RV1 |
| BYTE-LENGTH(FUNCTION UPPER-CASE(X)) — function reference as argument | LEGAL: the argument is the temporary elementary data item produced by the inner function (same size as X for UPPER-CASE). For NUMERIC inner functions under native arithmetic the temp item's representation — hence its byte length — is IMPLEMENTOR-DEFINED. | §2023:8.4.3.2.4 GR1–GR2 (temp data item; 'An argument being evaluated may itself be a function-identifier') + §2023:15.4.1 (native arithmetic: representation defined by the implementor) |
| BYTE-LENGTH of a dynamic-length elementary item currently holding 7 bytes of data | 7 — 'the current length of argument-1 in bytes'; prefix/delimiter storage excluded per the NOTE. | §2023:15.14.4 RV5 |

### ⚠ Gotchas

- LENGTH is §2023:15.50 (line 36454), NOT §2023:15.49 as the task guessed — §2023:15.49 is INTEGER-PART. Cite §2023:15.50 everywhere.
- LOUD: the spec does NOT define byte counts for DISPLAY, NATIONAL, BINARY, COMP, or PACKED-DECIMAL — every one is implementor-specified (§2023:13.18.60.4 GR7, GR8, GR4, GR6, GR11; §2023:8.1.2 even makes bits-per-byte implementor-specified). Only FLOAT-BINARY-32/64/128 and FLOAT-DECIMAL-16/34 have spec-pinned sizes (via ISO/IEC 60559 interchange formats, GR14–18). The compiler must pin and DOCUMENT its widths (e.g., 1-byte alphanumeric chars, national=UTF-16 2 bytes vs UCS-4 4 bytes, COMP ladder, packed nibbles) — these become implementor-defined items, not spec derivations.
- COMP-3 is NOT an ISO/IEC 1989:2023 usage — the §2023:13.18.60.2 general format lists only COMPUTATIONAL/COMP (no COMP-1/2/3); the ISO name is PACKED-DECIMAL [WITH NO SIGN]. Supporting the spelling COMP-3 is a dialect extension decision.
- BINARY-CHAR/SHORT/LONG/DOUBLE (GR12) are specified by MINIMUM RANGES (2**7…2**64), and 'The implementor may allow a wider range' — 1/2/4/8 bytes is implied, not literally mandated.
- Argument asymmetry vs LENGTH: BYTE-LENGTH permits only alphanumeric/national literals (§2023:15.14.3 AR1); LENGTH (§2023:15.50.3 AR1) additionally permits BOOLEAN literals. Neither permits numeric literals.
- Table 21 (line 34171) lists 'Num1' and §2023:15.3(10) defines Numeric arguments as 'an arithmetic expression or a numeric data item' — but §2023:15.14.3 AR1's specific text permits only data items (+ the named literals/based-entry/type-name). An arithmetic expression has no defined storage representation; the specific §2023:15.14.3 rule should govern the binder (reject bare arithmetic expressions; accept numeric DATA ITEMS of any usage). Flag as a deliberate binder decision.
- Groups: YES (any class/category, incl. index/object/pointer/boolean items per Table 21). Variable-length groups are explicitly permitted (rules 6/7 — required by §2023:15.3's blanket restriction). BUT §2023:15.3 also says a TYPE-NAME argument shall not describe a variable-length group.
- ODO split is subtle: a normal ODO-group data-item argument uses SENDING rules = CURRENT DEPENDING value (§2023:15.14.4 RV2b + §2023:13.18.38.4 GR8b); only based-entries-not-associated-with-data and type-names use receiving rules = MAXIMUM (r2a). The CONSTANT AS BYTE-LENGTH OF variant (§2023:13.10.4 GR5) flips ODO groups to MAXIMUM — compile-time constant ≠ runtime intrinsic on the same operand.
- Rule 3: implicit FILLER positions (alignment/SYNCHRONIZED padding) ARE included in the returned value — a typed-native compiler that has no physical padding must decide what its 'implicit filler' story is for BYTE-LENGTH of groups.
- Rule 7 (PHYSICAL on a variable-length group 'not physically located where it is defined') returns only the length of the implementor-defined POINTER — and contains a spec typo: 'returns the same value same value'.
- LENGTH quirk worth mirroring: §2023:15.50.4 RV6 measures dynamic-length elementary items 'in bytes' — identical wording to BYTE-LENGTH r5 — even though LENGTH otherwise counts positions; for a national dynamic-length item the literal spec text makes LENGTH return BYTES, not characters.
- Function references are legal arguments (§2023:8.4.3.2.4 GR1/GR2), but BYTE-LENGTH of a NUMERIC function's temp item under native arithmetic is implementor-defined (§2023:15.4.1) — avoid goldens that depend on it, or pin the compiler's temp-item representation explicitly.
- ANY LENGTH items: §2023:15.14 says nothing about them; only the CONSTANT entry explicitly forbids ANY LENGTH data-names (§2023:13.10.3 SR10). Runtime BYTE-LENGTH of an ANY LENGTH formal is spec-silent — treat as a design decision (current length is the natural reading via the data-item leg).
- PHYSICAL keyword parsing: it is a plain keyword INSIDE the argument parens after argument-1 (Key2), not a separate argument — grammar must accept FUNCTION BYTE-LENGTH ( arg PHYSICAL ).
- EC funnel: bad argument evaluation → EC-ARGUMENT-FUNCTION (§2023:15.3); over-max returned length → EC-ARGUMENT-FUNCTION (§2023:15.4); with checking disabled the function result is implementor-defined.
- §2023:8.4.3.2.3 SR12: 'An integer function other than the integer form of the ABS function shall not be specified where an unsigned integer is required' — BYTE-LENGTH is an integer function, so it is NOT usable where an unsigned integer is required (e.g., PICTURE repetition); the CONSTANT AS BYTE-LENGTH OF form exists for the compile-time case.

## `spec:date-window` — DATE-TO-YYYYMMDD §2023:15.23 / DAY-TO-YYYYDDD §2023:15.25 / YEAR-TO-YYYY §2023:15.100 / SECONDS-PAST-MIDNIGHT §2023:15.80

### Sections found

| § | Title | spec line |
|---|---|---|
| 15.23 | DATE-TO-YYYYMMDD function (15.23.1 General / 15.23.2 General format / 15.23.3 Argument rules / 15.23.4 Returned value rule) | 35152 |
| 15.25 | DAY-TO-YYYYDDD function (15.25.1 General / 15.25.2 General format / 15.25.3 Argument rules / 15.25.4 Returned value rule) | 35265 |
| 15.80 | SECONDS-PAST-MIDNIGHT function (15.80.1 General / 15.80.2 General format / 15.80.3 Returned value rules — NO argument-rules subsection, the function takes no arguments) | 37996 |
| 15.100 | YEAR-TO-YYYY function (15.100.1 General / 15.100.2 General format / 15.100.3 'Arguments rule' [sic, spec's own heading] / 15.100.4 Returned value rules) | 39063 |
| 15.5.5 | Standard numeric time form (range definition used by 15.80) | 34087 |
| 7.3.17 | LEAP-SECOND directive (GR1 default OFF; GR4/GR5 bound the standard numeric time form range) | 4612 |
| 15.3 | Arguments — EC-ARGUMENT-FUNCTION on argument-rule violation (paragraph at line 33761; EC table row 'Fatal' at line 24636) | 33761 |
| D.31.5.4 | Annex D SECONDS-PAST-MIDNIGHT example (informative): 5:14:27.812479168304 -> 18867.812479168304 | 48885 |

### Semantics

ALL THREE WINDOWING FUNCTIONS share one argument shape and one formula, with DATE-TO-YYYYMMDD and DAY-TO-YYYYDDD defined BY REFERENCE to YEAR-TO-YYYY.

=== §2023:15.100 YEAR-TO-YYYY ===
General format (15.100.2): `FUNCTION YEAR-TO-YYYY ( argument-1 [ argument-2 [ argument-3 ] ] )` — nested optionality: argument-3 requires argument-2.
Arguments rule (15.100.3):
 1) "Argument-1 shall be a nonnegative integer that is less than 100." (0 ALLOWED here.)
 2) "Argument-2 shall be an integer." (Negative legal — spec NOTE uses (–15).)
 3) "If argument-2 is omitted, the function shall be evaluated as though 50 were specified for argument-2."
 4) "Argument-3 shall be an integer greater than 1600 and less than 10000." (1601..9999.)
 5) "If argument-3 is omitted, the function shall be evaluated as though the following were specified for argument-3: FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4)))" [sic — unbalanced paren is a transcription artifact; = the current year at execution].
 6) "The sum of the values of argument-2 and argument-3 shall be less than 10000 and greater than 1699." (So maximum-year ∈ [1700, 9999].)
Returned value rules (15.100.4) — THE EXACT WINDOWING FORMULA:
 1) "Maximum-year is calculated as follows: (argument-2 + argument-3)"
 2a) "When the following condition is true: FUNCTION MOD (maximum-year, 100) >= argument-1 — The equivalent arithmetic expression is (argument-1 + 100 * (FUNCTION INTEGER (maximum-year/100)))"
 2b) "Otherwise, the equivalent arithmetic expression is (argument-1 + 100 * (FUNCTION INTEGER (maximum-year/100) – 1))"
FUNCTION INTEGER is floor; maximum-year >= 1700 so plain truncating division is equivalent. Net effect: result is the unique year in the 100-year window [maximum-year-99, maximum-year] whose low-order two digits equal argument-1. argument-2 is a SIGNED OFFSET from the execution year (argument-3) to the window's ENDING year — NOT a window size; the window is always exactly 100 years. NOTE 2 (15.100.4): omitting argument-3 gives a SLIDING window; a FIXED window is achieved by "specifying suitable values for argument-2 and argument-3, such that the sum of argument-2 and argument-3 defines the ending year of the desired 100-year interval."
Type: integer (15.100.1).

=== §2023:15.23 DATE-TO-YYYYMMDD ===
Format (15.23.2): `FUNCTION DATE-TO-YYYYMMDD ( argument-1 [ argument-2 [ argument-3 ] ] )`.
Argument rules (15.23.3): 1) "Argument-1 shall be a positive integer less than 1000000." (POSITIVE — 0 excluded; NOTE: "This function does not check argument-1 to ensure that it is a valid date. The returned value can be an argument to the TEST-DATE-YYYYMMDD function to check its validity."). 2) arg-2 integer. 3) omitted arg-2 -> 50. 4) arg-3 integer >1600 and <10000. 5) omitted arg-3 -> (FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4))). 6) "The sum of the year at the time of execution and the value of argument-2 shall be less than 10000 and greater than 1699." [wording differs from 15.25/15.100 — see gotchas].
Returned value rule (15.23.4 rule 1): "(FUNCTION YEAR-TO-YYYY (YY, argument-2, argument-3) * 10000 + mmdd) where YY = FUNCTION INTEGER (argument-1/10000), mmdd = FUNCTION MOD (argument-1, 10000), and where argument-1, argument-2 and argument-3 are the same as argument-1, argument-2, and argument-3 of the DATE-TO-YYYYMMDD function reference itself." Type: integer.

=== §2023:15.25 DAY-TO-YYYYDDD ===
Format (15.25.2): `FUNCTION DAY-TO-YYYYDDD ( argument-1 [ argument-2 [ argument-3 ] ] )`.
Argument rules (15.25.3): 1) "Argument-1 shall be a positive integer less than 100000." (NOTE points to TEST-DAY-YYYYDDD for validity.) 2) arg-2 integer. 3) omitted -> 50. 4) arg-3 1601..9999. 5) omitted -> (FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4))). 6) "The sum of the values of argument-2 and argument-3 shall be less than 10000 and greater than 1699."
Returned value rule (15.25.4 rule 1): "(FUNCTION YEAR-TO-YYYY (YY, argument-2, argument-3) * 1000 + nnn) where YY = FUNCTION INTEGER (argument-1/1000), nnn = FUNCTION MOD (argument-1, 1000)". Type: integer.

=== §2023:15.80 SECONDS-PAST-MIDNIGHT ===
Format (15.80.2): `FUNCTION SECONDS-PAST-MIDNIGHT` — NO arguments, NO parentheses. Type (15.80.1): "The type of this function is numeric." — NUMERIC, NOT INTEGER; fractional seconds are intended.
Returned value rules (15.80.3): 1) "The returned value is in standard numeric time form." 2) "The returned value is the current local time of day provided by the system on which the function is evaluated, expressed in seconds past midnight." 3) "The implementor shall specify the precision to which this value is returned." (implementor-defined item 171, line 39697 — required, must be documented). 4) "The implementor shall specify whether the returned value may be greater than or equal to 86,400 when the LEAP-SECOND directive with the ON phrase is in effect." (item 112, line 39541).
Range via §2023:15.5.5: "If the LEAP-SECOND directive with the OFF phrase is in effect, the value shall be greater than or equal to zero and less than 86,400. If ... ON ... greater than or equal to zero and less than 86,401." §2023:7.3.17.4 GR1: LEAP-SECOND defaults OFF -> practical range [0, 86400). Annex D.31.5.4 (informative): "if the current time in the operating environment is 5:14:27.812479168304, the returned value would be as close to 18867.812479168304 as the operating environment was capable of providing."

=== Error conditions (all four) ===
§2023:15.3 Arguments (line 33761): "If the evaluation of an argument results in an incorrect value for that argument or for the returned value according to the rules specified in the function definition and no exception condition was raised during item identification or expression evaluation, the EC-ARGUMENT-FUNCTION exception condition is set to exist. ... If the EC-ARGUMENT-FUNCTION exception condition is set to exist and checking for EC-ARGUMENT-FUNCTION is not enabled, the implementor defines the result of the function reference." EC-ARGUMENT-FUNCTION is Fatal (table row, line 24636). Violations for the trio: arg-1 out of range (negative/zero-where-positive-required/too large), arg-3 outside 1601..9999, arg-2+arg-3 outside [1700, 9999]. SECONDS-PAST-MIDNIGHT has no argument rules to violate.

### Hand-derived expected values (golden material)

| Input | Expected | Rule |
|---|---|---|
| FUNCTION YEAR-TO-YYYY (4, 23, 1995)  [spec NOTE 1 form: 'in the year 1995 ... (4, 23)'] | 2004 | §2023:15.100.4 RVR 1+2a: maximum-year = 23+1995 = 2018; MOD(2018,100)=18 >= 4 -> 4 + 100*INTEGER(2018/100) = 4 + 100*20 = 2004. Confirmed by §2023:15.100.4 NOTE 1. |
| FUNCTION YEAR-TO-YYYY (98, -15, 2008) | 1898 | §2023:15.100.4 RVR 1+2b: maximum-year = -15+2008 = 1993; MOD(1993,100)=93 < 98 -> 98 + 100*(INTEGER(1993/100)-1) = 98 + 100*(19-1) = 1898. Confirmed by §2023:15.100.4 NOTE 1. |
| FUNCTION YEAR-TO-YYYY (49, 50, 1999)  [window-boundary pair, upper leg] | 2049 | §2023:15.100.4 RVR 2a: maximum-year = 50+1999 = 2049; MOD(2049,100)=49 >= 49 -> 49 + 100*INTEGER(2049/100) = 49 + 100*20 = 2049 (the window's ENDING year). |
| FUNCTION YEAR-TO-YYYY (50, 50, 1999)  [window-boundary pair, wraps to window start] | 1950 | §2023:15.100.4 RVR 2b: maximum-year = 2049; MOD(2049,100)=49 < 50 -> 50 + 100*(INTEGER(2049/100)-1) = 50 + 100*19 = 1950. Window is [1950, 2049] — the 49-vs-50 flip exists ONLY because MOD(maximum-year,100)=49 here. |
| FUNCTION YEAR-TO-YYYY (0, 50, 2026)  [arg-1 = 0 is legal: 'nonnegative'] | 2000 | §2023:15.100.3 AR1 permits 0; §2023:15.100.4 RVR 2a: maximum-year = 2076; MOD(2076,100)=76 >= 0 -> 0 + 100*20 = 2000. |
| FUNCTION YEAR-TO-YYYY (77, 50, 2026)  [default-args shape pinned to exec year 2026] | 1977 | §2023:15.100.4 RVR 2b: maximum-year = 2076; MOD=76 < 77 -> 77 + 100*(20-1) = 1977. (And (76, 50, 2026) -> 2076 via 2a: the sliding window for exec-year 2026 with default arg-2=50 is [1977, 2076].) |
| FUNCTION DATE-TO-YYYYMMDD (851003, 10, 2002) | 19851003 | §2023:15.23.4 RVR1: YY = INTEGER(851003/10000) = 85, mmdd = MOD(851003,10000) = 1003; YEAR-TO-YYYY(85,10,2002): maximum-year = 2012, MOD(2012,100)=12 < 85 -> 85 + 100*(20-1) = 1985; 1985*10000 + 1003 = 19851003. Confirmed by §2023:15.23.4 NOTE 1. |
| FUNCTION DATE-TO-YYYYMMDD (981002, -10, 1994) | 18981002 | §2023:15.23.4 RVR1: YY=98, mmdd=1002; YEAR-TO-YYYY(98,-10,1994): maximum-year = 1984, MOD=84 < 98 -> 98 + 100*(19-1) = 1898; 1898*10000 + 1002 = 18981002. Confirmed by §2023:15.23.4 NOTE 1. |
| FUNCTION DATE-TO-YYYYMMDD (490101, 50, 1999) vs (500101, 50, 1999)  [boundary through the composite function] | 20490101 vs 19500101 | §2023:15.23.4 RVR1 + §2023:15.100.4: YY=49 -> MOD(2049,100)=49>=49 -> 2049 -> 2049*10000+0101 = 20490101; YY=50 -> 49<50 -> 1950 -> 19500101. |
| FUNCTION DAY-TO-YYYYDDD (10004, 20, 2002) | 2010004 | §2023:15.25.4 RVR1: YY = INTEGER(10004/1000) = 10, nnn = MOD(10004,1000) = 4; YEAR-TO-YYYY(10,20,2002): maximum-year = 2022, MOD=22 >= 10 -> 10 + 100*20 = 2010; 2010*1000 + 4 = 2010004. Confirmed by §2023:15.25.4 NOTE 1. |
| FUNCTION DAY-TO-YYYYDDD (95005, -10, 2013) | 1995005 | §2023:15.25.4 RVR1: YY=95, nnn=5; YEAR-TO-YYYY(95,-10,2013): maximum-year = 2003, MOD=3 < 95 -> 95 + 100*(20-1) = 1995; 1995*1000 + 5 = 1995005. Confirmed by §2023:15.25.4 NOTE 1. |
| FUNCTION SECONDS-PAST-MIDNIGHT at local time 05:14:27.812479168304 | 18867.812479168304 (to implementor-documented precision; 5*3600 + 14*60 + 27 = 18867) | §2023:15.80.3 RVR 1-3 + Annex D.31.5.4 (informative): 'the returned value would be as close to 18867.812479168304 as the operating environment was capable of providing'. Range [0, 86400) under default LEAP-SECOND OFF (§2023:15.5.5, §2023:7.3.17.4 GR1/GR5). |

### ⚠ Gotchas

- PHASE-DOC ASSUMPTION WRONG (the exact thing the task asked to verify): argument-2 is NOT a 'window size' and NOT a yy-cutoff. The window is ALWAYS exactly 100 years. Argument-2 is a SIGNED integer offset added to argument-3 (the year at time of execution) to produce maximum-year = the ENDING year of the window (§2023:15.100.4 RV1; §2023:15.100.1). Default arg-2 = 50 (§2023:15.100.3 AR3) => default sliding window [exec_year-49, exec_year+50]. 'argument-3 = base year default current' is correct: default is FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4)) (§2023:15.100.3 AR5).
- The '49 vs 50' boundary is NOT intrinsic to the default: the flip point is at argument-1 = MOD(maximum-year, 100). With arg-2=50, arg-3=1999 (max=2049) the flip is exactly 49->2049 vs 50->1950; with arg-3=2000 (max=2050) it moves to 50->2050 vs 51->1951. Goldens exercising the boundary MUST pin argument-3 (a golden using only defaults is time-dependent and flips every calendar year).
- Argument-1 sign constraints DIFFER across the trio: YEAR-TO-YYYY arg-1 is 'nonnegative ... less than 100' (0 legal, §2023:15.100.3 AR1); DATE-TO-YYYYMMDD arg-1 is 'positive ... less than 1000000' (0 ILLEGAL, §2023:15.23.3 AR1); DAY-TO-YYYYDDD arg-1 is 'positive ... less than 100000' (0 ILLEGAL, §2023:15.25.3 AR1). Neither date function validates that arg-1 is a real calendar date (explicit NOTEs pointing at TEST-DATE-YYYYMMDD / TEST-DAY-YYYYDDD).
- §2023:15.23.3 AR6 is worded differently from its siblings: 'The sum of the year at the time of execution and the value of argument-2 shall be less than 10000 and greater than 1699' — vs §2023:15.25.3 AR6 / §2023:15.100.3 AR6 which say 'the sum of the values of argument-2 and argument-3'. Since argument-3 is defined as 'the year at the time of execution' (§2023:15.23.1) they coincide when arg-3 is defaulted; if a program passes an explicit arg-3 different from the real current year, a hyper-literal reading of 15.23 would check exec-year+arg-2 rather than arg-3+arg-2. Recommend implementing arg-2+arg-3 uniformly (matches 15.25/15.100 and the by-reference delegation to YEAR-TO-YYYY, whose own rule 6 governs the nested call anyway) — but the wording difference is real in the spec text.
- SECONDS-PAST-MIDNIGHT is type NUMERIC, not integer (§2023:15.80.1) — fractional seconds are intended (Annex D.31.5.4 example has 12 fractional digits). Precision is implementor-defined AND MUST BE DOCUMENTED (§2023:15.80.3 RV3; implementor-defined item 171 at line 39697, 'required'). Pick and document a precision (e.g. what the .NET clock gives).
- SECONDS-PAST-MIDNIGHT takes NO arguments and its general format has NO parentheses: `FUNCTION SECONDS-PAST-MIDNIGHT` (§2023:15.80.2). Range: [0, 86400) under LEAP-SECOND OFF which is the default (§2023:7.3.17.4 GR1 implies OFF; GR5/§2023:15.5.5); under LEAP-SECOND ON the ceiling is 86401 and whether >=86400 can actually be returned is implementor-defined (§2023:15.80.3 RV4; item 112 at line 39541). It is 'current LOCAL time of day' (§2023:15.80.3 RV2) — local, not UTC.
- Optionality is NESTED in all three formats: ( argument-1 [ argument-2 [ argument-3 ] ] ) — argument-3 cannot be supplied without argument-2. Negative argument-2 is legal and the spec NOTEs write it parenthesized: (−10), (−15) — the FUNCTION-arg grammar must accept a unary-minus/parenthesized expression there.
- Argument-rule violations => EC-ARGUMENT-FUNCTION (Fatal) per §2023:15.3 (line 33761), unless another EC was raised during item identification/expression evaluation (that one wins); with EC checking not enabled the function result is implementor-defined (implementor item 90, line 39483). Violation set for the trio: arg-1 out of range, arg-3 outside 1601..9999, and arg-2+arg-3 outside [1700, 9999] (rule 6).
- FUNCTION INTEGER in the formulas is floor, but maximum-year is guaranteed >= 1700 (rule 6), so truncating integer division is safe; MOD's divisor 100 is positive so MOD(maximum-year,100) is in 0..99. No negative-operand edge cases can arise for conforming arguments.
- Markdown transcription artifacts in the spec file (cosmetic, do not implement literally): §2023:15.100.3 AR5 shows 'FUNCTION NUMVAL (FUNCTION CURRENT-DATE (1:4)))' with an unbalanced trailing paren (lost opening paren; §2023:15.23/§2023:15.25 show the balanced form); §2023:15.23.4 shows the multiply as '\*'; §2023:15.100.3's heading is 'Arguments rule' (singular/plural inverted vs siblings) — cite headings exactly as printed.
- The two composite functions are defined purely BY DELEGATION to YEAR-TO-YYYY (§2023:15.23.4 / §2023:15.25.4: 'argument-2 and argument-3 are the same as ... of the DATE-TO-YYYYMMDD/DAY-TO-YYYYDDD function reference itself') — implement ONE windowing core (YEAR-TO-YYYY) and have the other two split arg-1 with /10000 (or /1000) + MOD and recombine *10000 (or *1000). Matches the singular-mechanism rule.

## `spec:validators` — TEST-DATE-YYYYMMDD §2023:15.90 / TEST-DAY-YYYYDDD §2023:15.91 / TEST-NUMVAL §2023:15.93 / TEST-NUMVAL-C §2023:15.94

### Sections found

| § | Title | spec line |
|---|---|---|
| 15.67 | NUMVAL function | 37288 |
| 15.68 | NUMVAL-C function | 37363 |
| 15.90 | TEST-DATE-YYYYMMDD function | 38483 |
| 15.91 | TEST-DAY-YYYYDDD function | 38543 |
| 15.93 | TEST-NUMVAL function | 38633 |
| 15.94 | TEST-NUMVAL-C function | 38699 |
| D.31.3.8 | TEST-DATE-YYYYMMDD function (informative, confirms codes 0/1/2/3) | 48770 |
| D.31.3.9 | TEST-DAY-YYYYDDD function (informative, confirms codes 0/1/2) | 48775 |

### Semantics

Header format in E:/COBOL/specs/ISO_COBOL_2023.md: sections are `## 15.NN Title`, subsections `### 15.NN.M` (EXCEPT §2023:15.67.4 and §2023:15.68.4 which are mis-leveled as `## 15.67.4` / `## 15.68.4`).

=== §2023:15.90 TEST-DATE-YYYYMMDD (type: integer; argument rule 1: "Argument-1 shall be an integer") ===
§2023:15.90.4 Returned value rule 1 — an if/else-if CHAIN, so precedence is year → month → day:
 a) "If the value of argument-1 is less than 16 010 000 or greater than 99 999 999" → (1). NOTE 1: "The year is not within the range 1601 to 9999."
 b) "Otherwise, if the value of FUNCTION MOD (argument-1 10000) is less than 100 or greater than 1299" → (2). NOTE 2: "The month is not within the range 1 through 12." (MOD 10000 yields MMDD; valid band is 0100..1299.)
 c) "Otherwise, if the value of FUNCTION MOD (argument-1 100) is less than 1 or greater than the number of days in the month determined by FUNCTION INTEGER (FUNCTION MOD (argument-1 10000) / 100) of the year determined by FUNCTION INTEGER (argument-1 / 10000)" → (3). NOTE 3: "The day is not valid for the given year and month." (Gregorian leap rules: div-by-4 except centuries unless div-by-400.)
 d) "Otherwise" → (0). Confirmed by informative D.31.3.8: 0 valid; 1 year subfield out of range; 2 month; 3 day.

=== §2023:15.91 TEST-DAY-YYYYDDD (type: integer; argument-1 shall be an integer) ===
§2023:15.91.4 Returned value rule 1 (chain, year → day):
 a) "If the value of argument-1 is less than 1 601 000 or greater than 9 999 999" → (1). NOTE 1: year not in 1601..9999.
 b) "Otherwise, if the value of FUNCTION MOD (argument-1 1000) is less than 1 or greater than the number of days in the year determined by FUNCTION INTEGER (argument-1 / 1000)" → (2). NOTE 2: "The day is not valid in the given year." (365 or 366 by Gregorian leap rule.)
 c) "Otherwise" → (0). Confirmed by D.31.3.9: 0 valid; 1 year; 2 day. There is NO code 3 for this function.

=== §2023:15.93 TEST-NUMVAL (type: integer; argument rule 1: alphanumeric or national literal, or data item of class alphanumeric or national) ===
§2023:15.93.4 Returned value rule 1 — THREE legs, not two:
 a) content conforms to NUMVAL argument rules → (0).
 b) "Otherwise, if one or more characters are in error, the position of the first character in error" (1-based ordinal position), with four numbered sub-notes:
   1. "Because one or more spaces following one or more digits is valid, if one or more spaces are embedded within a string of numeric characters, the returned value is the position of the first non-space character following the spaces. If argument-1 is '0 1', the returned value will be 3." (i.e. the error position is the digit AFTER the embedded spaces, not the space itself.)
   2. native arithmetic: >31 digits → position of the 32nd digit (if no prior error).
   3. standard-binary arithmetic: >35 digits → position of the 36th digit.
   4. standard-decimal arithmetic: >34 digits → position of the 35th digit.
 c) "Otherwise, (FUNCTION LENGTH (argument-1) + 1)." NOTE: "These errors include, but are not limited to: argument-1 is zero-length, argument-1 contains only spaces, argument-1 contains valid characters but is incomplete, such as the string ' +.'." So all-spaces returns LENGTH+1 (not the position of any space), zero-length returns 1, and a syntactically-open prefix like ' +.' returns LENGTH+1.

=== §2023:15.94 TEST-NUMVAL-C (type: integer) ===
General format (§2023:15.94.2): FUNCTION TEST-NUMVAL-C ( argument-1 [LOCALE [locale-name-1]] [ANYCASE] ) where argument-2 is STACKED as the alternative to the LOCALE phrase — i.e. YES, TEST-NUMVAL-C takes the currency string as argument-2 (mutually exclusive with LOCALE), plus an orthogonal optional ANYCASE keyword. §2023:15.94.3 AR1: "The argument rules for the TEST-NUMVAL-C function are the same as those specified in 15.68, NUMVAL-C function, Arguments."
§2023:15.94.4 Returned value rule 1: textually IDENTICAL structure to §2023:15.93.4 — a) conforms to NUMVAL-C argument rules → (0); b) position of first character in error with the SAME four sub-notes ('0 1'→3; 32nd/36th/35th-digit positions per arithmetic mode); c) otherwise (FUNCTION LENGTH (argument-1) + 1) with the same NOTE (zero-length / only spaces / incomplete like ' +.').

=== §2023:15.67 NUMVAL accepted syntax (what TEST-NUMVAL must parse) ===
Rule 1, two formats: (A) [space-string] [+|−] [space-string] {digit [. [digit]] | . digit} [space-string]  — leading sign; (B) [space-string] {digit [. [digit]] | . digit} [space-string] [+|−|CR|DB] [space-string] — trailing sign. digit = string of one or more 0-9; space-string = one or more spaces; CR/DB "in uppercase or lowercase, or a combination". Note 'digit [. [digit]]' makes a trailing decimal point with no fraction ('5.') VALID; a bare '.' is not. Rule 2: "Leading and trailing spaces in argument-1 are ignored. Embedded spaces in argument-1 are ignored only if they appear before the first digit." Rules 3–4: total digits ≤31 (native) / ≤35 (standard-binary) / ≤34 (standard-decimal). Rule 5: period is the decimal separator; under DECIMAL-POINT IS COMMA the comma "shall be used ... instead of the character period". Returned value rules: 1) the numeric value; 2) negative if argument-1 contains CR, DB, or the minus sign.

=== §2023:15.68 NUMVAL-C accepted syntax (what TEST-NUMVAL-C must parse) ===
General format: FUNCTION NUMVAL-C ( argument-1 [LOCALE [locale-name-1] | argument-2] [ANYCASE] ). Argument rules: 1) argument-1 category alphanumeric or national. 2) argument-2 same class as argument-1, "shall contain at least one non-space character", leading/trailing spaces in it ignored, and it "shall not contain any of the digits 0 through 9; the characters '*', '+', '−', ',', or '.'; or the two consecutive letters 'CR' or 'DB'" in any case; interior spaces ARE allowed in the currency string. 3) If neither argument-2 nor LOCALE: exactly one currency string for the compilation unit (the default currency sign or the SPECIAL-NAMES one). 4) Non-LOCALE formats: (A) [space-string] [+|−] [space-string] [currency] [space-string] {digit [, digit]... [. [digit]] | . digit} [space-string] — sign BEFORE currency; (B) [space-string] [currency] [space-string] {digit [, digit]... [. [digit]] | . digit} [space-string] [+|−|CR|DB] [space-string] — trailing sign/CR/DB. currency matches argument-2 (or the default currency sign) "character for character". 4d) comma = grouping separator, period = decimal separator; DECIMAL-POINT IS COMMA swaps BOTH roles. 4f) ANYCASE → currency matching done as if both sides were lowercased per LOWER-CASE. 5) LOCALE mode uses LC_MONETARY fields (currency_symbol/int_curr_symbol, sign posn, mon_decimal_point, mon_thousands_sep/mon_grouping); EC-LOCALE-MISSING if unavailable — but LOCALE is the project's ledgered decision-3 non-support. 6–7) digit caps 31/35/34 as in NUMVAL. Returned value rules: 1) the numeric value; 2) "The currency string, if any, and any grouping separators preceding the decimal separator are ignored"; 3) non-LOCALE: negative iff argument-1 contains CR, DB, or a minus sign. NOTE the grouping groups are arbitrary-length digit strings ('digit [, digit]...' where digit is ANY run of ≥1 digits) — there is NO 3-digit-group constraint, so '1,23,4.5' conforms.

### Hand-derived expected values (golden material)

| Input | Expected | Rule |
|---|---|---|
| FUNCTION TEST-DATE-YYYYMMDD (20240229) | 0 | §2023:15.90.4 rule 1d — 2024 is a Gregorian leap year, Feb has 29 days |
| FUNCTION TEST-DATE-YYYYMMDD (16001231) | 1 | §2023:15.90.4 rule 1a — 16001231 < 16010000 (year 1600 < 1601) |
| FUNCTION TEST-DATE-YYYYMMDD (20241301) | 2 | §2023:15.90.4 rule 1b — MOD(arg,10000)=1301 > 1299 (month 13) |
| FUNCTION TEST-DATE-YYYYMMDD (20240001) | 2 | §2023:15.90.4 rule 1b — MOD(arg,10000)=0001 < 100 (month 0) |
| FUNCTION TEST-DATE-YYYYMMDD (20230229) | 3 | §2023:15.90.4 rule 1c — 2023 not a leap year, Feb has 28 days |
| FUNCTION TEST-DATE-YYYYMMDD (20240431) | 3 | §2023:15.90.4 rule 1c — April has 30 days |
| FUNCTION TEST-DATE-YYYYMMDD (16000230) | 1 | §2023:15.90.4 chain precedence — year check (1a) fires before month/day |
| FUNCTION TEST-DAY-YYYYDDD (2024366) | 0 | §2023:15.91.4 rule 1c — 2024 leap year has 366 days |
| FUNCTION TEST-DAY-YYYYDDD (2023366) | 2 | §2023:15.91.4 rule 1b — 2023 has 365 days |
| FUNCTION TEST-DAY-YYYYDDD (1900366) | 2 | §2023:15.91.4 rule 1b — 1900 is NOT leap (century not divisible by 400) |
| FUNCTION TEST-DAY-YYYYDDD (2000366) | 0 | §2023:15.91.4 rule 1c — 2000 divisible by 400, leap |
| FUNCTION TEST-DAY-YYYYDDD (1600100) | 1 | §2023:15.91.4 rule 1a — 1600100 < 1601000 (year 1600) |
| FUNCTION TEST-DAY-YYYYDDD (2024000) | 2 | §2023:15.91.4 rule 1b — MOD(arg,1000)=0 < 1 |
| FUNCTION TEST-NUMVAL ('123.45') | 0 | §2023:15.93.4 rule 1a via §2023:15.67.3 format A |
| FUNCTION TEST-NUMVAL (' + 12 ') | 0 | §2023:15.93.4 rule 1a; §2023:15.67.3 AR2 — embedded spaces before the first digit are ignored |
| FUNCTION TEST-NUMVAL ('123cr') | 0 | §2023:15.93.4 rule 1a; §2023:15.67.3 AR1 — CR/DB any case combination, trailing (format B) |
| FUNCTION TEST-NUMVAL ('5.') | 0 | §2023:15.93.4 rule 1a; §2023:15.67.3 'digit [ . [ digit ] ]' — fraction digits optional after the period |
| FUNCTION TEST-NUMVAL ('0 1') | 3 | §2023:15.93.4 rule 1b sub-note 1 — verbatim spec example: first non-space character AFTER embedded spaces |
| FUNCTION TEST-NUMVAL ('1,234') | 2 | §2023:15.93.4 rule 1b; §2023:15.67.3 AR5 — comma is not a valid character unless DECIMAL-POINT IS COMMA (then it IS the decimal separator: '1,234' → 0) |
| FUNCTION TEST-NUMVAL ('1.2.3') | 4 | §2023:15.93.4 rule 1b — second '.' at position 4 is the first character in error |
| FUNCTION TEST-NUMVAL ('') [zero-length] | 1 | §2023:15.93.4 rule 1c — LENGTH(arg)+1 = 0+1; NOTE lists zero-length explicitly |
| FUNCTION TEST-NUMVAL ('    ') [4 spaces] | 5 | §2023:15.93.4 rule 1c — all-spaces is a c) case: LENGTH+1, NOT the position of a space |
| FUNCTION TEST-NUMVAL (' +.') | 4 | §2023:15.93.4 rule 1c NOTE — verbatim 'incomplete' example: LENGTH(3)+1 |
| FUNCTION TEST-NUMVAL ('1234567890123456789012345678901234567890') [40 digits, native arithmetic] | 32 | §2023:15.93.4 rule 1b sub-note 2 — position of the 32nd digit (>31-digit cap, §2023:15.67.3 AR3) |
| FUNCTION TEST-NUMVAL-C ('$1,234.56') [currency '$'] | 0 | §2023:15.94.4 rule 1a via §2023:15.68.3 rule 4a format A/B |
| FUNCTION TEST-NUMVAL-C ('-$123.45') [currency '$'] | 0 | §2023:15.94.4 rule 1a — §2023:15.68.3 format A: sign precedes currency |
| FUNCTION TEST-NUMVAL-C ('$123.45CR') [currency '$'] | 0 | §2023:15.94.4 rule 1a — §2023:15.68.3 format B: currency + trailing CR |
| FUNCTION TEST-NUMVAL-C ('$-123') [currency '$'] | 2 | §2023:15.94.4 rule 1b — sign AFTER currency matches neither §2023:15.68.3 format; '-' at position 2 is first in error |
| FUNCTION TEST-NUMVAL-C ('1234$') [currency '$'] | 5 | §2023:15.94.4 rule 1b — currency precedes digits in BOTH §2023:15.68.3 formats; trailing '$' at position 5 in error |
| FUNCTION TEST-NUMVAL-C ('$12X4') [currency '$'] | 4 | §2023:15.94.4 rule 1b — 'X' at ordinal position 4 |
| FUNCTION TEST-NUMVAL-C ('0 1') | 3 | §2023:15.94.4 rule 1b sub-note 1 — same verbatim example as §2023:15.93 |
| FUNCTION TEST-NUMVAL-C ('   ') [3 spaces] | 4 | §2023:15.94.4 rule 1c — LENGTH+1; NOTE lists only-spaces |
| FUNCTION TEST-NUMVAL-C ('usd 12' 'USD') [no ANYCASE] | 1 | §2023:15.94.4 rule 1b — §2023:15.68.3 rule 4a: currency matches 'character for character'; 'u' at position 1 fails |
| FUNCTION TEST-NUMVAL-C ('usd 12' 'USD' ANYCASE) | 0 | §2023:15.94.4 rule 1a — §2023:15.68.3 rule 4f: ANYCASE lowercases both sides for currency matching |
| FUNCTION TEST-NUMVAL-C ('1,23,4.5') [currency '$' omitted in string] | 0 | §2023:15.94.4 rule 1a — §2023:15.68.3 rule 4a 'digit [ , digit ] ...': grouping groups are arbitrary-length; currency itself is optional in the format |

### ⚠ Gotchas

- THIRD returned-value leg the P11 doc Step 6 summary (PHASE-11-intrinsics-backlog-tierc-codec.md:405-406) omits: §2023:15.93.4/§2023:15.94.4 rule 1c returns FUNCTION LENGTH(argument-1)+1 when no specific character is in error — zero-length → 1, all-spaces → LENGTH+1 (NOT the position of a space), and 'valid but incomplete' strings like ' +.' → LENGTH+1. The doc says only '0 else the 1-based position of the first offending character'; goldens must cover the c) leg.
- The P11 doc's runtime signature `CobolIntrinsics.TestNumvalC(string, string currency, bool commaMode)` (line 410-411) has no ANYCASE parameter, but §2023:15.94.2's general format includes an optional ANYCASE keyword that is ORTHOGONAL to the LOCALE-vs-argument-2 choice (usable with argument-2 or with the default currency). Only the LOCALE phrase is the ledgered decision-3 non-support (doc lines 52, 104, 472, 650) — ANYCASE is not covered by that exclusion. Check whether the existing NumvalC runtime handles ANYCASE; TEST-NUMVAL-C must mirror whatever NUMVAL-C accepts (§2023:15.94.1: 'verify that the NUMVAL-C function will produce a valid numeric result').
- The digit-cap error positions are ARITHMETIC-MODE dependent (§2023:15.93.4/§2023:15.94.4 rule 1b sub-notes 2-4): native → 32nd digit, standard-binary → 36th digit, standard-decimal → 35th digit. The returned value is the ordinal position of that DIGIT character in argument-1 (separators/spaces in between shift it), so the runtime needs the active ARITHMETIC mode (P10 landed ARITHMETIC IS STANDARD, so this is live).
- Embedded-space error position: per §2023:15.93.4 rule 1b sub-note 1 the reported position is the first NON-SPACE character AFTER the embedded spaces ('0 1' → 3, not 2). A naive parser that reports the space's own position is wrong per verbatim spec example.
- §2023:15.90.4 date checks form an if/else-if CHAIN: year (1) is checked before month (2) before day (3) — 16000230 returns 1, not 2. Same for §2023:15.91 (year before day). TEST-DAY-YYYYDDD has NO code 3.
- TEST-DATE/TEST-DAY take an INTEGER argument (§2023:15.90.3/§2023:15.91.3 AR1), not a string — no character positions; codes confirmed twice (normative rules + informative D.31.3.8/D.31.3.9). Year band is 1601–9999 (lower bounds 16 010 000 and 1 601 000 written with thousands-spaces in the spec).
- NUMVAL 'digit [ . [ digit ] ]' makes a trailing decimal point with no fraction digits VALID ('5.' → TEST-NUMVAL 0); a bare '.' or ' +.' is invalid (c-leg). Do not require a digit after the period when digits precede it.
- NUMVAL-C currency placement: currency PRECEDES the digits in BOTH §2023:15.68.3 rule 4a formats — there is NO trailing-currency form ('1234$' invalid) and NO currency-then-sign form ('$-123' invalid; leading sign only via format A where sign comes BEFORE currency). Also a leading sign and a trailing sign/CR/DB cannot coexist (they are in different formats).
- NUMVAL-C grouping: 'digit [ , digit ] ...' where digit is ANY run of >=1 digits — NO 3-digit-group constraint ('1,23,4.5' conforms). §2023:15.68.4 RV2 ignores 'grouping separators preceding the decimal separator' — commas after the decimal separator are not part of the format (error).
- DECIMAL-POINT IS COMMA: for NUMVAL (§2023:15.67.3 AR5) comma REPLACES period as decimal separator; for NUMVAL-C (§2023:15.68.3 rule 4d) the two characters SWAP roles (comma=decimal, period=grouping). The commaMode flag in the planned runtime signatures must implement the swap for -C, not just a decimal-char substitution.
- TEST-NUMVAL/TEST-NUMVAL-C argument-1 may be NATIONAL as well as alphanumeric (§2023:15.93.3; §2023:15.68.3 AR1); CR/DB and E-case rules are stated per character set. Positions are ordinal CHARACTER positions.
- §2023:15.94.3 imports ALL §2023:15.68.3 argument rules, including the argument-2 constraints (same class as argument-1; >=1 non-space character; must not contain digits, '*', '+', '−', ',', '.', or 'CR'/'DB' in any case; interior spaces allowed, leading/trailing spaces ignored) and rule 3 (no argument-2/LOCALE → the ONE compilation-unit currency string, i.e. the SPECIAL-NAMES/default currency sign — matches the planned bind-time default-currency injection).
- Markdown quirk in the spec file: §2023:15.67.4 and §2023:15.68.4 'Returned value rules' headers are at H2 level ('## 15.67.4') instead of H3 — grep for '## 15.6[78].4' if anchoring on them.
- The spec's own D.31 annex (informative) matches the normative rules exactly — no contradiction found between §2023:15.90/§2023:15.91 and D.31.3.8/9, and no contradiction with the P11 doc's edition attribution (2002) claims; the only P11-doc drifts found are the missing c)-leg (LENGTH+1) nuance and the missing ANYCASE parameter noted above.

## `spec:concat-smallest` — CONCAT(ENATE) §2023:15.18 / SMALLEST-ALGEBRAIC §2023:15.83

### Sections found

| § | Title | spec line |
|---|---|---|
| §2023:15.18 | CONCAT function | 34819 |
| §2023:15.18.1 | General (argument-type → function-type table) | 34822 |
| §2023:15.18.2 | General format: FUNCTION CONCAT ( argument-1, argument-2 … ) | 34839 |
| §2023:15.18.3 | Argument rules (3 rules) | 34844 |
| §2023:15.18.4 | Returned value rules (4 rules) | 34853 |
| §2023:15.83 | SMALLEST-ALGEBRAIC function | 38111 |
| §2023:15.83.1 | General (Integer→Integer, Numeric→Numeric) | 38114 |
| §2023:15.83.2 | General format: FUNCTION SMALLEST-ALGEBRAIC ( argument-1 ) | 38128 |
| §2023:15.83.3 | Argument rules (4 rules; AR4 = native-arith implementor-defined) | 38133 |
| §2023:15.83.4 | Returned value rules (2 rules + NOTE table of expected results) | 38144 |
| §2023:15.3 | Arguments (general intrinsic argument rules; EC-ARGUMENT-FUNCTION at line 33761) | 33707 |
| Table 21 | Table of functions (CONCAT row 34175; SMALLEST-ALGEBRAIC row 34300 — both rows defective vs normative rules) | 34147 |
| §2023:8.3.3.6.3/8.3.3.6.4 | Figurative constants: substitutable for 'literal' (rule 1, line 6318); length rules GR3 a/b/c (lines 6365-6371) | 6318 |
| §2023:8.9 word list | Intrinsic-function-name list: CONCAT at 10954, SMALLEST-ALGEBRAIC at 11020 (CONCATENATE absent) | 10941 |
| Annex E.2 item 13 | FUNCTION ALL INTRINSIC — CONCAT and SMALLEST-ALGEBRAIC listed among NEW intrinsic function names (BASECONVERT, CONCAT, CONVERT, FIND-STRING, MODULE-NAME, SMALLEST-ALGEBRAIC, SUBSTITUTE) | 49178 |
| Annex E.3 item 23 | "FUNCTION CONCAT ... has been added" — new in 2023 | 50283 |
| Annex E.3 item 29 | "FUNCTION SMALLEST-ALGEBRAIC ... has been added" — new in 2023 | 50302 |
| Annex D.32 | Alternatives to HIGHEST/LOWEST/SMALLEST-ALGEBRAIC (informative; loosely says numeric-edited — do NOT follow) | 48935 |
| Annex A item 180 | Implementor-defined: SMALLEST-ALGEBRAIC argument usage under native arithmetic (cites 15.83 AR4) | 39721 |
| §2023:15.43 | HIGHEST-ALGEBRAIC (contrast: its AR1 DOES allow numeric-edited; SMALLEST-ALGEBRAIC's does not) | 36126 |

### Semantics

== NAMING VERDICT (load-bearing) == The 2023 spec §2023:15.18 defines CONCAT. The word CONCATENATE has ZERO occurrences anywhere in specs/ISO_COBOL_2023.md — not in Annex D substitution/alternative lists, not in archaic/obsolete lists, not in the reserved/intrinsic word lists. Annex E.3 item 29->23 (line 50283): \"FUNCTION CONCAT. The CONCAT function has been added to be able to concatenate data items in the same fashion as the concatenation operator does for literals.\" It also appears in the Foreword new-intrinsics list (line 1230) and Annex E.2 item 13 (line 49178) as one of the \"new intrinsic function names\" prohibited as user-defined words under FUNCTION ALL INTRINSIC. So per this spec CONCAT is NEW-IN-2023, and there is no evidence CONCATENATE was ever an ISO name (see gotchas).

== §2023:15.18 CONCAT ==
Format (15.18.2): FUNCTION CONCAT ( argument-1, argument-2 … ) — variable arity, >= 2 arguments.
AR1: \"Argument-1 and argument-2 shall be data items or literals of class alphabetic, alphanumeric, boolean, numeric or national.\"
AR2: \"If any argument is usage national, all arguments shall be usage national, otherwise all arguments shall be usage display.\" (no display/national mixing — mixed is a compile-time violation).
AR3: \"If argument-1 or argument-2 is numeric, it shall be usage display or national and shall be an unsigned integer.\" (signed or non-integer numeric operands illegal; binary/packed numeric illegal via AR2+AR3 usage restriction).
RVR1: \"The returned value ... shall contain all of the characters in argument-1 followed by all of the characters in argument-2.\"
RVR2: \"If argument-1 is of class or usage national, the function will return a national value.\"
RVR3: \"if argument-1 is usage display, then if argument-1 and all argument-2 are of class alphabetic, the function will return an alphabetic value, otherwise the function will return an alphanumeric value.\" (Literals are class alphanumeric per §2023:8.3.3.2, to which §2023:8.5.2.1 delegates a literal's class — so all-literal CONCAT returns alphanumeric even if every character is a letter.)
RVR4: \"If more than one argument-2 is specified, execution proceeds as if the CONCAT function was performed on each argument 2 where the result of the concatenation as specified in Returned value rule 1 becomes argument-1 in the next iteration\" — left fold.
Type table (15.18.1): All alphabetic→Alphabetic; Alphanumeric→Alphanumeric; Boolean usage display→Alphanumeric; Numeric usage display→Alphanumeric; Boolean usage national→National; Numeric usage national→National; National→(cell empty in transcription; National per RVR2).
Numeric operands: a usage-display unsigned-integer data item contributes its digit-character string per its PICTURE (PIC 9(4) VALUE 7 contributes \"0007\"); a numeric literal contributes its digit characters (\"123\"); the result is alphanumeric (display) / national (national) — never numeric.
Figurative constants: §2023:15.18 is silent, but §2023:8.3.3.6.3 SR1 (line 6318): \"A figurative constant may be used whenever 'literal' appears in a format or when a rule allows it\" (AR1 says \"literals\"; no syntax rule in 15.18.3 prohibits). Length via §2023:8.3.3.6.4 GR3 (context does not specify a length): (b) non-ALL figurative constant = ONE character; (c) ALL literal-1 = the length of literal-1. So CONCAT(SPACE, \"X\") = \" X\" (derived, not explicit — see gotchas). Class per GR1: national character value when context requires national (i.e., other args national, AR2), else alphanumeric.
Errors: no CONCAT-specific EC; general §2023:15.3 (line 33761): a bad argument value sets EC-ARGUMENT-FUNCTION; if checking not enabled, implementor defines the result of the function reference.

== §2023:15.83 SMALLEST-ALGEBRAIC ==
General (15.83.1): \"returns a value that is equal to the smallest algebraic value that may represent the difference between two values represented in argument-1.\" Function type: Integer argument → Integer; Numeric argument → Numeric. NOTE: argument types limited because of returned-value rules tied to the arithmetic mode.
Format (15.83.2): FUNCTION SMALLEST-ALGEBRAIC ( argument-1 ) — exactly one argument.
AR1: \"Argument-1 shall be a data item of category numeric and shall not be an integer function or numeric function.\" → the argument is a DATA ITEM ONLY: no literals, no arithmetic expressions, no function results, and NO numeric-edited items (contrast §2023:15.43.3 AR1 HIGHEST-ALGEBRAIC: \"category numeric or numeric-edited\").
AR2: standard-decimal arithmetic in effect → argument-1 shall not have standard-binary floating-point usage. AR3: standard-binary in effect → not standard-decimal floating-point usage. AR4: native arithmetic → \"the usage restrictions for argument-1 shall be implementor-defined\" (Annex A implementor-defined item 180, line 39721: must be documented in the implementor's user documentation).
RVR1: for a floating-point argument, its data description shall be such that any value permitted by that description passes an IN-ARITHMETIC-RANGE test.
RVR2: \"The value returned is equal to the positive algebraic value of smallest finite magnitude that may be used to increment argument-1.\" → the resolution/step implied by argument-1's DATA DESCRIPTION (PICTURE scale incl. P-scaling, usage); it depends ONLY on the description, never on runtime contents — statically foldable per description (except native-arith implementor latitude, AR4).
Spec NOTE table of expected results (lines 38152-38166): S999→+1; S9PP→+100; S9(4) BINARY→+1; 99V9(3)→+.001; BINARY-CHAR SIGNED→+1; BINARY-CHAR UNSIGNED→+1.
Annex D.32 (informative): MOVE SMALLEST-ALGEBRAIC (numeric-item) TO numeric-item ≡ SET numeric-item TO NEAREST-TO-ZERO IN-ARITHMETIC-RANGE — a useful cross-check identity for goldens.

### Hand-derived expected values (golden material)

| Input | Expected | Rule |
|---|---|---|
| FUNCTION CONCAT("AB", "CD") | "ABCD" (class alphanumeric — literals are class alphanumeric, so RVR3 'otherwise' leg) | §2023:15.18.4 RVR1 + RVR3 |
| FUNCTION CONCAT("A", "B", "C", "D") | "ABCD" via left fold: ((A+B)+C)+D | §2023:15.18.4 RVR4 + RVR1 |
| 01 N PIC 9(4) VALUE 7.  FUNCTION CONCAT(N, "X") | "0007X" (usage-display unsigned-integer item contributes its full digit string; result alphanumeric) | §2023:15.18.3 AR3 + §2023:15.18.4 RVR1/RVR3 + §2023:15.18.1 type table (Numeric usage Display → Alphanumeric) |
| FUNCTION CONCAT(123, "-A") | "123-A" (unsigned integer literal permitted; result alphanumeric) | §2023:15.18.3 AR1+AR3, §2023:15.18.4 RVR1/RVR3 |
| 01 A1 PIC AA VALUE "AB". 01 A2 PIC A VALUE "C".  FUNCTION CONCAT(A1, A2) | "ABC" with function type ALPHABETIC (all args class alphabetic, usage display) | §2023:15.18.4 RVR3 + §2023:15.18.1 type table (All alphabetic → Alphabetic) |
| FUNCTION CONCAT(N"AB", N"CD") | N"ABCD" (national result) | §2023:15.18.3 AR2 + §2023:15.18.4 RVR2 |
| FUNCTION CONCAT(N"AB", "CD") — mixed national + display | COMPILE-TIME REJECT (all arguments must be usage national if any is) | §2023:15.18.3 AR2 |
| 01 S PIC S9(3) VALUE 5.  FUNCTION CONCAT(S, "X") — signed numeric arg | REJECT (numeric argument shall be an unsigned integer) | §2023:15.18.3 AR3 |
| FUNCTION CONCAT(SPACE, "X") | " X" (non-ALL figurative constant = one character) — DERIVED, §2023:15.18 itself is silent on figurative constants | §2023:8.3.3.6.3 SR1 + §2023:8.3.3.6.4 GR3b + §2023:15.18.4 RVR1 |
| 01 X PIC S999.  FUNCTION SMALLEST-ALGEBRAIC(X) | +1 (regardless of X's runtime contents) | §2023:15.83.4 RVR2 + spec NOTE table (S999 → +1) |
| 01 X PIC 99V9(3).  FUNCTION SMALLEST-ALGEBRAIC(X) | 0.001 | §2023:15.83.4 RVR2 + NOTE table (99V9(3) → +.001) |
| 01 X PIC S9PP.  FUNCTION SMALLEST-ALGEBRAIC(X) | +100 (P-scaling: representable values are multiples of 100) | §2023:15.83.4 RVR2 + NOTE table (S9PP → +100) |
| 01 X BINARY-CHAR UNSIGNED.  FUNCTION SMALLEST-ALGEBRAIC(X) | +1 (integer arg → integer function type) | §2023:15.83.4 RVR2 + NOTE table + §2023:15.83.1 type table |
| FUNCTION SMALLEST-ALGEBRAIC(5) or SMALLEST-ALGEBRAIC(A + B) or SMALLEST-ALGEBRAIC(edited-item) | COMPILE-TIME REJECT (argument shall be a DATA ITEM of category numeric; not a literal/expression/function; numeric-edited NOT permitted) | §2023:15.83.3 AR1 |

### ⚠ Gotchas

- LOUD — CONCATENATE DOES NOT EXIST in the 2023 spec: zero grep hits in all 53731 lines, including Annex D alternatives/substitution lists and the archaic/obsolete lists. CONCAT is documented as ADDED in this edition (Annex E.3 item 23 line 50283 'has been added'; Foreword new-intrinsics list line 1230; Annex E.2 item 13 line 49178 lists it among NEW intrinsic function names). The P11 plan/task premise ('CONCATENATE = the 2002/2014 ISO name removed in 2023') is NOT supported by this spec — a 2023 removal/rename of an ISO-2002 function would appear in the E.2 incompatibility or D substitution lists, and it does not. CONCATENATE is a vendor-extension name (MF/GnuCOBOL/ACU); any 'CONCATENATE window' should be re-scoped as a dialect/extension aliasing decision, not an ISO edition window.
- SMALLEST-ALGEBRAIC's argument is a DATA ITEM ONLY: §2023:15.83.3 AR1 'shall be a data item of category numeric and shall not be an integer function or numeric function' — no literals, no arithmetic expressions, no function results, and NO numeric-edited items. This is stricter than HIGHEST/LOWEST-ALGEBRAIC (§2023:15.43.3 AR1: 'category numeric or numeric-edited'). Informative Annex D.32 (line 48946) loosely says the three functions 'apply to any type of numeric and numeric-edited item' — normative AR1 governs; do not follow D.32.
- Table 21 rows are defective synopses — normative section rules govern: the SMALLEST-ALGEBRAIC row (line 34300) says Arguments 'Anum1 or Nat1 or Num1', contradicting AR1 (numeric data item only), and its 'Value returned' phrase ('smallest positive number that can be represented') is looser than RVR2 ('smallest finite magnitude that may be used to increment'). The CONCAT row (line 34175) has generic boilerplate in its 'Value returned' cell.
- §2023:15.18.1 type table's last row is '| National | |' — the function-type cell is empty (transcription/spec defect). RVR2 supplies the answer: national argument-1 → national result.
- CONCAT returns ALPHABETIC only when argument-1 is usage display AND every argument is class alphabetic (RVR3). Literals are class alphanumeric, so an all-letter all-literal CONCAT still returns alphanumeric — only alphabetic DATA ITEMS (PIC A...) yield an alphabetic result.
- CONCAT numeric operands: AR3 restricts to UNSIGNED INTEGERS of usage display or national. PIC S9.., non-integer (V), and binary/packed numeric arguments are invalid. A valid usage-display integer item contributes its full PICTURE-width digit string (leading zeros included).
- Figurative constants in CONCAT are permitted only by derivation (§2023:8.3.3.6.3 SR1: usable 'whenever literal appears ... or when a rule allows it'; §2023:15.18.3 AR1 says 'literals'; nothing prohibits them). Length comes from §2023:8.3.3.6.4 GR3: one character for non-ALL forms (GR3b), length of literal-1 for ALL "lit" (GR3c). §2023:15.18 never mentions them explicitly — treat the CONCAT(SPACE,...) golden as an interpretation, or gate it accordingly.
- SMALLEST-ALGEBRAIC under NATIVE arithmetic (the project default situation): AR4 makes the argument usage restrictions implementor-defined — Annex A item 180 (line 39721) REQUIRES this be documented in the implementor's user documentation. The implementing session must pick + document the native-arithmetic usage set (the NOTE table implies at least DISPLAY, BINARY, BINARY-CHAR, and V/P-scaled fixed-point should work).
- SMALLEST-ALGEBRAIC depends only on argument-1's DATA DESCRIPTION, never runtime content — it is compile-time constant-foldable per description. Function type: integer description → integer function, else numeric (§2023:15.83.1 table).
- Runtime argument-value failures in intrinsics raise EC-ARGUMENT-FUNCTION per the general §2023:15.3 rule (line 33761); if EC checking is not enabled the function result is implementor-defined.
- Cross-check identity for a SMALLEST-ALGEBRAIC golden (Annex D.32, line 48952-48958): MOVE SMALLEST-ALGEBRAIC (numeric-item) TO numeric-item ≡ SET numeric-item TO NEAREST-TO-ZERO IN-ARITHMETIC-RANGE.
- FUNCTION ALL INTRINSIC interaction (Annex E.2 item 13, line 49178): within a REPOSITORY paragraph specifying FUNCTION ALL INTRINSIC, CONCAT and SMALLEST-ALGEBRAIC (and BASECONVERT/CONVERT/FIND-STRING/MODULE-NAME/SUBSTITUTE) are prohibited as user-defined words — a 2023-vs-2014 incompatibility the version matrix may want to cover.

## `spec:locale` — A.4.9(?) locale module + LOCALE keyword variants + §2023:4.2.7 disposition basis

### Sections found

| § | Title | spec line |
|---|---|---|
| 4.2.7 | Optional language elements | 2440 |
| 8.1.5 | Collating sequences (routes 'specific comparisons' to LOCALE-COMPARE / STANDARD-COMPARE) | 5267 |
| 8.2 / 8.2.1 | Locales — General (locale categories LC_COLLATE/LC_CTYPE/LC_MONETARY/LC_TIME etc.; current-locale model; EC-LOCALE-MISSING / EC-LOCALE-INVALID) | 5291 |
| 12.3.7 | SPECIAL-NAMES paragraph — ORDER TABLE ordering-name-1 IS literal-9 (format line 14157; GR 17 line 14627; NOTE 5 default table name line 14629) | 14157 |
| 14.6.13.1.6 | Exception-names and exception conditions (EC-LOCALE family lines 24720-24726; EC-ORDER-NOT-SUPPORTED line 24759) | 24611 |
| 15.3 | Arguments — rule 8 Locale-name (line 33736), rule 12 Ordering-name (line 33744) | 33707 |
| 15.6 | Summary of functions ('Loc means a locale' 34109; 'Ord means an ordering table' 34113) | 34096 |
| 15.51 | LOCALE-COMPARE function | 36527 |
| 15.52 | LOCALE-DATE function | 36585 |
| 15.53 | LOCALE-TIME function | 36626 |
| 15.54 | LOCALE-TIME-FROM-SECONDS function | 36675 |
| 15.57 | LOWER-CASE function (LOCALE keyword leg) | 36786 |
| 15.68 | NUMVAL-C function (LOCALE keyword leg) | 37363 |
| 15.85 | STANDARD-COMPARE function | 38217 |
| 15.94 | TEST-NUMVAL-C function (LOCALE keyword leg) | 38699 |
| 15.97 | UPPER-CASE function (LOCALE keyword leg) | 38902 |
| A.3 | Processor-dependent language element list (item 25, line 40170: STANDARD-COMPARE + EC-ORDER-NOT-SUPPORTED + ORDER TABLE clause dependent on ISO/IEC 14651:2020) | 40052 |
| A.4 / A.4.1 | Optional language element list — General (accept-syntax-only-when-claimed rule, line 40234) | 40229 |
| A.4.9 | Locale support and related functions (the locale optional module, items 1-13, lines 40379-40405) | 40379 |

### Semantics

ANNEX VERIFICATION — A.4.9 CONFIRMED. The locale module is exactly "A.4.9 Locale support and related functions" (line 40379). Its 13 items: 1) EC-LOCALE and EC-ORDER-NOT-SUPPORTED exception conditions in RAISING/USE/PERFORM WHEN/RAISE/TURN; 2) LOCALE-COMPARE (15.51); 3) LOCALE-DATE (15.52); 4) LOCALE-TIME (15.53); 5) LOCALE-TIME-FROM-SECONDS (15.54); 6) LOWER-CASE function, LOCALE keyword (15.57); 7) OBJECT-COMPUTER paragraph, CHARACTER CLASSIFICATION clause (12.3.6); 8) PICTURE clause, format 2: locale (13.18.40); 9) SET statement, format 11: set-locale and format 12: save-locale (14.9.39); 10) SPECIAL-NAMES paragraph: LOCALE clause and LOCALE phrases in the ALPHABET clause (12.3.7); 11) STANDARD-COMPARE function (15.85); 12) TEST-NUMVAL-C function, LOCALE keyword and locale-name-1 (15.94); 13) UPPER-CASE function, LOCALE keyword (15.97).

CONFORMANCE ROUTE FOR NON-SUPPORT — two governing sentences. §2023:4.2.7 (line 2442): "Language elements that an implementor may, but need not, implement are listed in A.4, Optional language element list. An implementor shall identify in user documentation the optional language elements for which that implementor claims support. If an implementor provides support for parts of an optional feature, user documentation shall identify the elements that are supported and those that are not supported. The provisions of 4.2.5, Implementor-defined language elements, apply for each optional language element for which support is claimed." A.4.1 General (line 40234): "An implementation shall accept the syntax and provide the functionality for an optional element only when support for that language element is claimed by the implementor." — i.e. when support is NOT claimed the implementation is not to accept the syntax at all; a loud compile-time rejection + user-doc listing IS the conforming disposition. A.4.1 line 40236 additionally: "Any associated syntax rules, general rules, other rules, exception conditions, and I-O status values are also optional, even if not explicitly listed." A.4.1 line 40242: "An implementor's user documentation shall identify optional language elements for which support is claimed."

STANDARD-COMPARE (§2023:15.85) — IS in A.4.9 (item 11, line 40401) but is NOT semantically locale-dependent. GF (15.85.2): FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ] [ argument-4 ] ). AR1/AR2: args of class alphabetic/alphanumeric/national; AR3 may differ; AR4 neither shall be a zero-length literal; AR5: ordering-name-1 "shall be associated with a cultural ordering table in the ORDER TABLE clause of the SPECIAL-NAMES paragraph... If ordering-name-1 is not specified, the default ordering table 'ISO 14651_2020_TABLE1' described in Annex A of ISO/IEC 14651:2020 shall be used"; AR6: argument-4 a positive nonzero integer (comparison level). RVR1: argument-4 unspecified => highest level defined in the table; RVR2: table/level unavailable => EC-ORDER-NOT-SUPPORTED (fatal); RVR3: mixed-class with national => other converted to national; RVR4: trailing-space truncation (all-spaces operand -> single space); RVR5: compared per ordering table+level; RVR6: returns "=", "<", ">"; RVR7: length 1. So it consumes an ISO/IEC 14651 cultural ordering table via SPECIAL-NAMES ORDER TABLE (§2023:12.3.7.4 GR17, line 14627) and ordering-name (§8.x line 5661: "An ordering-name identifies a cultural ordering table used in the execution of the STANDARD-COMPARE intrinsic function"; §2023:15.3 arg rule 12) — no locale category involved. INDEPENDENT second escape hatch: A.3 Processor-dependent list item 25 (lines 40170/40178): "The STANDARD-COMPARE intrinsic function, the EC-ORDER-NOT-SUPPORTED exception condition, and the ORDER TABLE clause in the SPECIAL-NAMES paragraph are dependent upon an implementation of ISO/IEC 14651:2020. The implementor need not accept the syntax or set the EC-ORDER-NOT-SUPPORTED exception condition to exist when support for ISO/IEC 14651:2020 is not provided." Cite BOTH A.4.9 item 11 and A.3 item 25 in the diagnostic; A.3 item 25 is the only Annex-A home for the ORDER TABLE clause (it is NOT listed in A.4.9).

THE FOUR LOCALE-* FUNCTIONS — all take a bare OPTIONAL POSITIONAL locale-name-1 (no LOCALE keyword):
- §2023:15.51 LOCALE-COMPARE: GF: FUNCTION LOCALE-COMPARE ( argument-1 argument-2 [ locale-name-1 ] ). Type alphanumeric. AR1/AR2 class alphabetic/alphanumeric/national, AR3 may differ, AR4 locale-name-1 shall be associated with a locale in SPECIAL-NAMES. RVR1 mixed-with-national => convert other to national; RVR2 trailing-space truncation (all-spaces -> single space); RVR3 locale-name-1 specified => that locale, else current locale; unavailable => EC-LOCALE-MISSING; RVR4 compared using the locale's cultural ordering (NOTE: not necessarily character-by-character); RVR5 returns '=', '<', '>'; RVR6 length 1. Per §2023:12.3.6-region rule (line 24221): uses category LC_COLLATE of the specified (else current) locale.
- §2023:15.52 LOCALE-DATE: GF: FUNCTION LOCALE-DATE ( argument-1 [ locale-name-1 ] ). Type alphanumeric. AR1: argument-1 class alphanumeric or national, exactly 8 character positions; AR2: content = YYYYMMDD as in CURRENT-DATE positions 1-8 and valid per that function; AR3 locale-name association. RVR1 locale selection + EC-LOCALE-MISSING as above; RVR2 formatted per locale field d_fmt; RVR3 returned length depends on the locale format.
- §2023:15.53 LOCALE-TIME: GF: FUNCTION LOCALE-TIME ( argument-1 [ locale-name-1 ] ). AR1: 6 character positions, class alphanumeric or national; AR2: hhmmss as CURRENT-DATE positions 9-14; AR3 exceptions: a) hours 00 through 24, b) seconds 00 through 99 (leap-second NOTE); AR4 locale-name association. RVR1 locale selection + EC-LOCALE-MISSING; RVR2 formatted per locale field t_fmt; RVR3 length locale-dependent.
- §2023:15.54 LOCALE-TIME-FROM-SECONDS: GF: FUNCTION LOCALE-TIME-FROM-SECONDS ( argument-1 [ locale-name-1 ] ). AR1: argument-1 a numeric value in standard numeric time form; AR2 locale-name association. RVR1-RVR3 identical shape to 15.53 (t_fmt; EC-LOCALE-MISSING).

FUNCTIONS WITH A LOCALE KEYWORD PHRASE — exhaustive (grep of LOCALE + locale-name across all of clause 15; no others exist):
- §2023:15.57 LOWER-CASE: GF: FUNCTION LOWER-CASE ( argument-1 [ LOCALE locale-name-1 ] ) — keyword form; locale-name-1 REQUIRED after LOCALE. RVR2: locale-name-1 specified => case correspondence from category LC_CTYPE of that locale; RVR3: not specified but a locale in effect for character classification per 12.3.6 OBJECT-COMPUTER => LC_CTYPE of that; RVR4: no locale in effect => implementor-defined correspondence; RVR5: result may differ in length when correspondence not one-to-one; RVR6: letters with no correspondence unchanged.
- §2023:15.97 UPPER-CASE: GF: FUNCTION UPPER-CASE ( argument-1 [ LOCALE locale-name-1 ] ) — mirror rules RVR2-RVR6 (LC_CTYPE, lowercase->uppercase).
- §2023:15.68 NUMVAL-C: GF (two-row stack): FUNCTION NUMVAL-C ( argument-1 [ LOCALE [ locale-name-1 ] ] [ ANYCASE ] ) where the second position is ALTERNATIVELY [ argument-2 ] (currency string) — i.e. LOCALE [locale-name-1] and argument-2 are mutually exclusive; locale-name-1 OPTIONAL after LOCALE (bare LOCALE => current locale). AR3: neither argument-2 nor LOCALE => single compilation-unit currency string; AR4: LOCALE not specified => the two literal monetary formats; AR5 (LOCALE specified): a) locale-name-1 shall be associated with a locale in SPECIAL-NAMES; category LC_MONETARY of that locale (else of the current locale) evaluates the monetary format; unavailable => EC-LOCALE-MISSING; AR5 ANYCASE sub-rule matches currency_symbol + first three characters of int_curr_symbol case-insensitively via LOWER-CASE with LOCALE locale-name-1. Returned-value rule 3 (line 37472): with LOCALE, negative iff argument-1 matches locale fields negative_sign and n_sign_posn; without LOCALE, negative iff argument-1 contains CR, DB, or a minus sign.
- §2023:15.94 TEST-NUMVAL-C: GF: FUNCTION TEST-NUMVAL-C ( argument-1 [LOCALE [ locale-name-1 ]] [ ANYCASE ] ) with the same [argument-2] alternative stack. AR1: argument rules = those of 15.68. RVR1: a) conforming => 0; b) else position of first character in error (sub-rule 1: '0 1' => 3; sub-rule 2: native arithmetic >31 digits => position of the 32nd digit; sub-rule 3: standard-binary >35 digits => 36th; sub-rule 4: standard-decimal >34 digits => 35th); c) otherwise LENGTH(argument-1)+1 (zero-length, all spaces, incomplete such as ' +.').
- NUMVAL (§2023:15.67) and TEST-NUMVAL (§2023:15.93) have NO LOCALE phrase — line 37297 NOTE: "Locale-based functionality equivalent to NUMVAL can be obtained by using the NUMVAL-C function with the LOCALE keyword... locale category LC_MONETARY will be used because there is no sign convention specified in locale category LC_NUMERIC."

EXCEPTION CONDITIONS (§2023:14.6.13.1.6 table, lines 24720-24726, 24759): EC-LOCALE (any locale related exception, category header); EC-LOCALE-IMP (Imp); EC-LOCALE-INCOMPATIBLE (Fatal, "The referenced locale does not specify the expected characters in LC_COLLATE"); EC-LOCALE-INVALID (Fatal, "Locale content is invalid or incomplete"); EC-LOCALE-INVALID-PTR (Fatal, "Pointer does not reference a saved locale"); EC-LOCALE-MISSING (Fatal, "The specified locale is not available"); EC-LOCALE-SIZE (Fatal, "Digits were truncated in locale editing"); EC-ORDER-NOT-SUPPORTED (Fatal, "Cultural ordering table or ordering level specified for STANDARD-COMPARE function not supported"). §2023:8.2.1 (line 5335) backs the runtime model: locale not found => EC-LOCALE-MISSING and the operation is unsuccessful; invalid/incomplete content => EC-LOCALE-INVALID.

DIAGNOSTIC WORDING CITATIONS: reject unsupported locale-module syntax citing "ISO/IEC 1989:2023 Annex A §2023:A.4.9 (Locale support and related functions), an optional language element; non-support documented per §2023:4.2.7 / §2023:A.4.1". For STANDARD-COMPARE and the ORDER TABLE clause additionally cite "Annex A §2023:A.3 item 25 (dependent upon an implementation of ISO/IEC 14651:2020; the implementor need not accept the syntax)".

### Hand-derived expected values (golden material)

| Input | Expected | Rule |
|---|---|---|
| FUNCTION LOCALE-COMPARE ( "ABC" "ABC" ) [if the module were supported] | '=' (alphanumeric, length 1) | §2023:15.51.4 returned-value rules 5 and 6 (equal operands compare equal regardless of locale ordering) |
| FUNCTION LOCALE-COMPARE ( "A  " "A" ) | '=' — trailing spaces truncated before comparison | §2023:15.51.4 RV2 (trailing spaces truncated; all-spaces operand truncates to a single space) + rule 5 |
| FUNCTION LOCALE-COMPARE ( X Y LOC-NAME ) where LOC-NAME's locale is unavailable | EC-LOCALE-MISSING (Fatal) set to exist | §2023:15.51.4 RV3; EC table §2023:14.6.13.1.6 |
| FUNCTION STANDARD-COMPARE ( "X" "X" ) | "=" (length 1); default table 'ISO 14651_2020_TABLE1', highest level defined | §2023:15.85.3 AR5 (default table), §2023:15.85.4 rules 1, 6, 7 |
| FUNCTION STANDARD-COMPARE with ordering table/level unavailable on the processor | EC-ORDER-NOT-SUPPORTED (Fatal) — but an implementor without ISO/IEC 14651:2020 support 'need not accept the syntax or set the... exception condition' | §2023:15.85.4 RV2 + Annex A §2023:A.3 item 25 |
| FUNCTION STANDARD-COMPARE ( "" "X" ) (zero-length literal) | compile-time violation — neither argument shall be a zero-length literal | §2023:15.85.3 argument rule 4 |
| FUNCTION TEST-NUMVAL-C ( "0 1" ) | 3 (position of first non-space character after embedded spaces) | §2023:15.94.4 RV1b 1 (worked example given in the rule itself) |
| FUNCTION TEST-NUMVAL-C ( " +." ) | 4 = LENGTH(argument-1)+1 (valid characters but incomplete) | §2023:15.94.4 RV1c + trailing NOTE |
| FUNCTION NUMVAL-C ( "1,234.56CR" ) — no LOCALE keyword | -1234.56 (negative because CR present) | §2023:15.68 returned-value rule 3: 'When the LOCALE keyword is not specified, the returned value is negative if argument-1 contains CR, DB, or a minus sign' + §2023:15.68.3 AR4 format |
| FUNCTION LOWER-CASE ( "AbC" ) — no locale in effect | "abc" (implementor-defined correspondence when no locale in effect; A-Z to a-z, same length) | §2023:15.57.4 rules 1, 4, 5 |
| FUNCTION LOCALE-DATE ( WS-7CHAR ) | compile-time violation — argument-1 shall be 8 character positions in length (YYYYMMDD per CURRENT-DATE 1-8) | §2023:15.52.3 argument rules 1-2 |
| FUNCTION LOCALE-TIME ( "240000" ) | valid input — hours 00 through 24 allowed; "250000" invalid; seconds up to 99 allowed | §2023:15.53.3 rule 3 a) and b) |
| Any use of LOCALE-COMPARE / LOCALE-DATE / LOCALE-TIME / LOCALE-TIME-FROM-SECONDS / STANDARD-COMPARE, or of the LOCALE keyword in LOWER-CASE / UPPER-CASE / NUMVAL-C / TEST-NUMVAL-C, when the A.4.9 module is not claimed | loud compile-time rejection (planned COBOL1518) naming the element + citing A.4.9 and §2023:4.2.7/A.4.1; the non-LOCALE forms of LOWER-CASE / UPPER-CASE / NUMVAL-C / TEST-NUMVAL-C keep working (they are NOT optional) | A.4.1: 'An implementation shall accept the syntax and provide the functionality for an optional element only when support for that language element is claimed by the implementor'; §2023:4.2.7 documented-non-support sentence; A.4.9 items 2-6, 11-13 |

### ⚠ Gotchas

- VERIFIED: the locale module IS A.4.9 ('Locale support and related functions', spec line 40379) — the plan's annex number is correct.
- STANDARD-COMPARE IS listed in A.4.9 (item 11) — but it is NOT locale-dependent semantically: it uses an ISO/IEC 14651:2020 cultural ordering table via the SPECIAL-NAMES ORDER TABLE clause (§2023:12.3.7.4 GR17) and ordering-name, never a locale category. It additionally has an INDEPENDENT non-support route: A.3 Processor-dependent list item 25 — 'The implementor need not accept the syntax or set the EC-ORDER-NOT-SUPPORTED exception condition to exist when support for ISO/IEC 14651:2020 is not provided.' Cite A.3 item 25 (not only A.4.9) for STANDARD-COMPARE and ORDER TABLE.
- The ORDER TABLE clause is NOT listed in A.4.9 (item 10 lists only the LOCALE clause + LOCALE phrases of ALPHABET) — its only Annex-A home is A.3 item 25. Dispose of ORDER TABLE via A.3 item 25, and of STANDARD-COMPARE via BOTH A.4.9 item 11 and A.3 item 25.
- SPEC ANOMALY (LOUD): NUMVAL-C's LOCALE keyword appears NOWHERE in Annex A — A.4.9 item 12 covers only TEST-NUMVAL-C's LOCALE keyword (15.94), and there is no NUMVAL-C row anywhere in A.3/A.4 (verified by grep over the whole annex region). Strictly read, NUMVAL-C LOCALE is not declared optional — but it is inoperable without the optional SPECIAL-NAMES LOCALE clause / SET locale machinery (A.4.9 items 9-10), and TEST-NUMVAL-C AR1 defers to NUMVAL-C's argument rules. Treat as a spec list omission: reject NUMVAL-C LOCALE with the same diagnostic, documenting the reasoning (A.4.9 items 9/10/12 + §2023:15.68.3 AR5a dependence on SPECIAL-NAMES locale association).
- Three DISTINCT LOCALE-argument syntax shapes — do not unify them: (a) LOCALE-COMPARE/LOCALE-DATE/LOCALE-TIME/LOCALE-TIME-FROM-SECONDS take a bare positional [ locale-name-1 ], no keyword; (b) LOWER-CASE/UPPER-CASE take [ LOCALE locale-name-1 ] — locale-name REQUIRED after the keyword; (c) NUMVAL-C/TEST-NUMVAL-C take [ LOCALE [ locale-name-1 ] ] — locale-name OPTIONAL (bare LOCALE = current locale), and the LOCALE phrase is a stacked ALTERNATIVE to argument-2 (currency string), followed by optional ANYCASE.
- Exhaustive LOCALE-phrase list across clause 15 (verified by grep of both 'LOCALE' and 'locale-name' over lines 33670-39600): exactly 15.51, 15.52, 15.53, 15.54 (positional) + 15.57, 15.68, 15.94, 15.97 (keyword). NUMVAL (15.67), TEST-NUMVAL (15.93), NUMVAL-F, TEST-NUMVAL-F have NO locale leg (15.67 NOTE at line 37297 confirms by pointing users to NUMVAL-C LOCALE).
- §2023:15.6 summary-table defects (individual sections govern): the LOWER-CASE (line 34250) and UPPER-CASE (line 34337) rows OMIT the LOCALE keyword argument entirely; line 34247 misspells the function as 'LOCAL-TIME-FROM-SECONDS'; the LOCALE-DATE row (34245) garbles its description ('format specified by argument-2 and a locale identified by argument-2' — actually locale field d_fmt per §2023:15.52.4 RV2).
- Spec-internal name inconsistency for the default ordering table: §2023:15.85.3 AR5 prints 'ISO 14651_2020_TABLE1' (space after ISO) while §2023:12.3.7 NOTE 5 prints 'ISO_14651_2020_TABLE1' (underscore). ISO/IEC 14651's own name uses the underscore; treat the §2023:15.85 spelling as a transcription artifact.
- A.4.1 (line 40236) makes the whole rule-closure optional, not just the listed syntax: 'Any associated syntax rules, general rules, other rules, exception conditions, and I-O status values are also optional, even if not explicitly listed' — so the EC-LOCALE family and EC-ORDER-NOT-SUPPORTED (A.4.9 item 1) need not be raisable/TURN-able when the module is not claimed.
- Non-support is only conforming when DOCUMENTED: §2023:4.2.7 requires the user documentation to identify claimed (and, for partial support, unclaimed) elements — the disposition commit should update user-facing docs (e.g. the conformance/optional-modules ledger) in the same change set, per process rule 4.
- A.4.9 items 7-10 mean the locale module also spans NON-intrinsic surface the disposition must cover: OBJECT-COMPUTER CHARACTER CLASSIFICATION (12.3.6), PICTURE format 2 locale editing (13.18.40, EC-LOCALE-SIZE at line 20907), SET formats 11/12 set-locale/save-locale (14.9.39, EC-LOCALE-INVALID-PTR/EC-LOCALE-MISSING at lines 31639/31660), and the SPECIAL-NAMES LOCALE clause + LOCALE phrases in ALPHABET (12.3.7).
- LOWER-CASE/UPPER-CASE subtlety if only the LOCALE keyword is rejected: their returned-value rules 3-4 still reference a 'locale in effect for character classification' via 12.3.6 (itself A.4.9 item 7) — with the whole module unclaimed, only rule 4 (implementor-defined correspondence) is reachable, which is the current invariant-culture behavior.

## `spec:tier-c-spec` — Tier-C spec basis (§2023:13.18.44 REDEFINES / USAGE GR / SAME RECORD AREA)

### Sections found

| § | Title | spec line |
|---|---|---|
| 13.18.44 | REDEFINES clause | 21470 |
| 13.18.44.3 | REDEFINES Syntax rules (SR1-SR17) | 21487 |
| 13.18.44.4 | REDEFINES General rules (GR1-GR3) | 21538 |
| 13.18.60 | USAGE clause | 22636 |
| 13.18.60.3 | USAGE Syntax rules (SR1-SR21) | 22712 |
| 13.18.60.4 | USAGE General rules (GR1-GR22+) | 22769 |
| 12.4.6.4 | SAME clause (covers SAME RECORD AREA; formats 1-3) | 15938 |
| 12.4.6.4.4 | SAME clause General rules (GR2 = record-area format) | 15996 |
| 13.16.3 | Data description entry Syntax rules (REDEFINES clause-combination bans) | 17207 |
| 13.18.45 | RENAMES clause (SR8 = pointer/object/strong-typed exclusion from range) | 21553 |
| 13.18.22 | EXTERNAL clause (SR at line 18693: not for class object or pointer) | 18672 |

### Semantics

ALL § numbers verified against E:/COBOL/specs/ISO_COBOL_2023.md (ISO/IEC 1989:2023).

== §2023:13.18.44 REDEFINES clause (line 21470) ==
General (13.18.44.1): "The REDEFINES clause allows the same computer storage area to be described by different data description entries."

STRONG-TYPING + POINTER/OBJECT BANS — the plan's SR12/14 claim is CORRECT, and these SAME rules also answer the pointer/OBJECT REFERENCE question:
- SR12 (line 21521): "The REDEFINES clause shall not be specified for a data item of class object, message-tag, or pointer or a strongly-typed group item." [the SUBJECT of the entry cannot be pointer/object/message-tag/strong group]
- SR14 (line 21525): "Data-name-2 shall not be of class object, message-tag, or pointer, a strongly-typed group item, or an item subordinate to a strongly-typed group item." [the REDEFINED item cannot be any of those either]

VARIABLE-LENGTH / ODO BANS — the plan's SR5/17 claim is CORRECT:
- SR5 (line 21497): "The data description entry for data-name-2 shall not contain an OCCURS clause. However, data-name-2 may be subordinate to an item whose data description entry contains an OCCURS clause. In this case, the reference to data-name-2 in the REDEFINES clause shall not be subscripted. Neither the original definition nor the redefinition shall include an occurs-depending table."
- SR17 (line 21533): "Neither data-name-2 nor the subject of the entry shall be a variable-length group or a dynamic-length elementary item." + NOTE 3: "REDEFINES can however be specified in an entry subordinate to a variable-length group or a dynamic-capacity table."

Other load-bearing SRs: SR2 level-numbers identical, not 66/88. SR3: not in level 1 file-section entries nor under an FD with FORMAT clause. SR4: no lower-level entry between data-name-2 and the subject. SR6: data-name-2 not qualified. SR7: multiple redefinitions each name the ORIGINAL definer. SR8: subject shall not be LARGER than data-name-2 "unless the data item referenced by data-name-2 has been specified with level number 1 and without the EXTERNAL clause." SR9: no VALUE in the entry or subordinates except level-88. SR10: new descriptions follow without intervening new-storage entries. SR11: data-name-2 may itself be subordinate to a REDEFINES entry. SR13: data-name-2 shall not contain CONSTANT RECORD. SR15: "The description of the subject of the entry shall be such that its required alignment is the same as the alignment of the data item referenced by data-name-2." (NOTE 2: implementations can add alignment requirements). SR16: data-name-2 not ANY LENGTH.

GRs: GR1 (line 21540): "Storage association for the subject of the entry starts at the first bit of the data item referenced by data-name-2 and continues over an area sufficient to contain the number of bits required by the data item referenced by the subject of the entry. If the subject of the entry requires more bits than the data item referenced by data-name-2, the storage area allocated for the data item referenced by data-name-2 and the subject of the entry is the number of bits required by the data item referenced by the subject of the entry. The size used for references to the data item referenced by data-name-2 is not changed." GR2: any of the data-names describing the same storage may reference it. GR3: VALIDATE uses each redefinition independently (PRESENT WHEN may select).

== §2023:13.18.60 USAGE clause GR4 (line 22785) ==
GR4 is BINARY-SPECIFIC, not a general rule: "The USAGE BINARY clause specifies that a radix of 2 is used to represent a numeric item in the storage of the computer. Each implementor specifies the precise effect of the USAGE BINARY clause upon the alignment and representation of the data item in the storage of the computer, including the representation of any algebraic sign. Sufficient computer storage shall be allocated by the implementor to contain the maximum range of values implied by the associated decimal picture character-string."
The GENERAL representation rule is GR2 (line 22773): "The USAGE clause specifies the manner in which a data item is represented in the storage of a computer. It does not affect the use of the data item..." Parallel implementor-defined-representation language appears in GR6 (COMPUTATIONAL), GR7 (DISPLAY: "Each implementor shall specify the size and representation of characters stored for usage DISPLAY"), GR8 (NATIONAL), GR9 (MESSAGE-TAG), GR10 (INDEX), GR11 (PACKED-DECIMAL). So the 'representation is implementor-defined' basis for a Tier-C byte codec is GR4+GR6+GR7+GR8+GR11 collectively, anchored by GR2.

== SAME RECORD AREA: §2023:12.4.6.4 SAME clause, General rules §2023:12.4.6.4.4, GR2 (line 16000) ==
Verified — GR2 is the record-area format rule with the exact 'implicit redefinition ... leftmost byte' text: "A record-area format SAME clause specifies that two or more files referenced by file-name-1, file-name-2 are to share a memory area for processing the current logical record. All of these files may be in the open mode at the same time, except that only one file that is also specified in a file-area format SAME clause may be open at that time. A logical record in the shared memory area is a logical record of each file open in the output mode and of the most recently-read file open in the input mode. This is equivalent to an implicit redefinition of the area with records aligned on the leftmost byte position. The record area is available to the runtime element when any file connector referenced by file-name-1, file-name-2, ... is open. When none of the file connectors is open, the record area is not available to the runtime element."

== POINTER / OBJECT REFERENCE redefinition & storage sharing — the paths are ALL closed by named rules ==
1) REDEFINES: §2023:13.18.44.3 SR12 (subject) + SR14 (data-name-2) — quoted above. No pointer/object/message-tag item on either side.
2) RENAMES: §2023:13.18.45.3 SR8 (line 21586): "None of the items within the range, including data-name-2 and data-name-3, if specified, shall be of class object, message-tag, or pointer, a strongly-typed group item, an item subordinate to a strongly-typed group item, a variable-length data item, or an occurs-depending table."
3) Group-containment loophole is closed by USAGE §2023:13.18.60.3 SR14 (line 22752): "A USAGE clause with the MESSAGE-TAG, OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or PROGRAM-POINTER phrase may be specified only for an elementary data item at level 1 or an elementary data item subordinate to a type declaration that includes the STRONG phrase." Derivation: a pointer either IS a level-1 elementary item (class pointer → REDEFINES SR12/14 bar it directly) or lives inside a STRONG typedef (any containing group is strongly-typed → the strong-group legs of SR12/14 + RENAMES SR8 bar it). Hence NO conforming program can overlay pointer/object storage via REDEFINES or RENAMES.
4) EXTERNAL sharing: §2023:13.18.22 SR (line 18693): "The EXTERNAL clause shall not be specified for a data item of class object or pointer."
5) Initialization corroboration (§2023:13.18.63.4 GR4): when VALUE clauses take effect, "data items of class message-tag, class object, and class pointer are initialized to null"; §2023:13.16.3 SR10 (line 17237): "The VALUE clause shall not be specified for data items of class index, message-tag, object, or pointer."
6) OBJECT REFERENCE in file section: USAGE §2023:13.18.60.3 SR15 (line 22754): "The USAGE OBJECT REFERENCE clause shall not be specified in the file section." (No equivalent explicit file-section ban found for POINTER — see gotchas re: SAME RECORD AREA.)

== Clause-combination bans relevant to Tier-C classification (§2023:13.16.3, line 17207) ==
SR3 (line 17215): "The REDEFINES clause shall not be specified in the same data description entry as the BASED, CONSTANT RECORD, or TYPEDEF clause." SR5 (line 17219): "The EXTERNAL clause shall not be specified in the same data description entry as the REDEFINES or BASED clause." §2023:13.18.63.3 VALUE SR12: no VALUE in an entry containing REDEFINES or subordinate to one. Also §2023:12.4.6.4.2 note: report files may appear only in file-area SAME (SR5 of §2023:12.4.6.4.3); sort/merge files never in file-area SAME (SR6).

### Hand-derived expected values (golden material)

| Input | Expected | Rule |
|---|---|---|
| 01 P USAGE POINTER. 01 Q REDEFINES P PIC X(8). | Compile-time REJECT: the redefined item (data-name-2) is class pointer | §2023:13.18.44.3 SR14: 'Data-name-2 shall not be of class object, message-tag, or pointer, a strongly-typed group item, or an item subordinate to a strongly-typed group item.' |
| 01 A PIC X(8). 01 P2 REDEFINES A USAGE POINTER. | Compile-time REJECT: the subject of the REDEFINES entry is class pointer | §2023:13.18.44.3 SR12: 'The REDEFINES clause shall not be specified for a data item of class object, message-tag, or pointer or a strongly-typed group item.' |
| 01 T-STRONG TYPEDEF STRONG. ... 01 G TYPE T-STRONG. 01 H REDEFINES G PIC X(n). | Compile-time REJECT: data-name-2 is a strongly-typed group item | §2023:13.18.44.3 SR14 (strongly-typed group leg); mirror case (strong group as subject) rejects under SR12 |
| 01 R. 05 N PIC 9. 05 T PIC X OCCURS 1 TO 5 DEPENDING ON N. 01 R2 REDEFINES R PIC X(6). | Compile-time REJECT: the original definition includes an occurs-depending table | §2023:13.18.44.3 SR5: 'Neither the original definition nor the redefinition shall include an occurs-depending table.' |
| 01 D PIC X DYNAMIC LENGTH. 01 E REDEFINES D PIC X(4). | Compile-time REJECT: data-name-2 is a dynamic-length elementary item (same for a variable-length group on either side) | §2023:13.18.44.3 SR17: 'Neither data-name-2 nor the subject of the entry shall be a variable-length group or a dynamic-length elementary item.' |
| 01 G OCCURS 5 TIMES PIC X. 01 H REDEFINES G PIC X(5). (data-name-2 itself has OCCURS) | Compile-time REJECT: data-name-2's entry contains an OCCURS clause | §2023:13.18.44.3 SR5 first sentence: 'The data description entry for data-name-2 shall not contain an OCCURS clause.' |
| WORKING-STORAGE: 01 A PIC X(4). 01 B REDEFINES A PIC 9(4). MOVE '1234' TO A; DISPLAY B | Displays 1234 — A and B name the same storage starting at the same first bit | §2023:13.18.44.4 GR1 ('Storage association ... starts at the first bit of the data item referenced by data-name-2') + GR2 (either data-name references that storage) |
| 01 A PIC X(2) (level 1, no EXTERNAL). 01 B REDEFINES A PIC X(10). | LEGAL; allocated area grows to 10 bytes; references to A still use size 2 | §2023:13.18.44.3 SR8 (larger subject allowed only when data-name-2 is level 1 without EXTERNAL) + GR1 last two sentences ('the storage area allocated ... is the number of bits required by the ... subject'; 'The size used for references to the data item referenced by data-name-2 is not changed.') |
| 05 A PIC X(2). 05 B REDEFINES A PIC X(10). (non-level-1 data-name-2, subject larger) | Compile-time REJECT: subject larger than data-name-2 and data-name-2 is not level 1 | §2023:13.18.44.3 SR8 |
| 01 A PIC X(4). 01 B REDEFINES A PIC 9(4) VALUE 5. | Compile-time REJECT: VALUE (non-88) inside a REDEFINES entry | §2023:13.18.44.3 SR9 + §2023:13.18.63.3 VALUE SR12 |
| SAME RECORD AREA FOR F1 F2; both OPEN OUTPUT; MOVE 'ABCDEF' TO REC-OF-F1 (PIC X(6)); DISPLAY REC-OF-F2 (PIC X(4)) | Displays ABCD — one shared record area, records overlaid leftmost-byte-aligned; a record written into it is simultaneously a logical record of every output-mode file in the clause | §2023:12.4.6.4.4 GR2: 'This is equivalent to an implicit redefinition of the area with records aligned on the leftmost byte position.' |
| SAME RECORD AREA FOR F1 F2; neither file open; reference REC-OF-F1 | Record area NOT available to the runtime element (unavailable-data condition) | §2023:12.4.6.4.4 GR2 last sentences: 'The record area is available ... when any file connector ... is open. When none of the file connectors is open, the record area is not available to the runtime element.' |
| 01 X REDEFINES Y ... where Y's entry has BASED (or the same entry has BASED/CONSTANT RECORD/TYPEDEF, or EXTERNAL) | Compile-time REJECT: forbidden clause combination | §2023:13.16.3 SR3 (REDEFINES not with BASED/CONSTANT RECORD/TYPEDEF in same entry) + §2023:13.16.3 SR5 (EXTERNAL not with REDEFINES or BASED); also §2023:13.18.44.3 SR13 (data-name-2 shall not contain CONSTANT RECORD) |
| 66 R RENAMES A THRU B where the A..B range contains a USAGE POINTER item (via strong typedef) | Compile-time REJECT: pointer-class item within a RENAMES range | §2023:13.18.45.3 SR8 (line 21586): range items shall not be 'of class object, message-tag, or pointer, a strongly-typed group item, an item subordinate to a strongly-typed group item, a variable-length data item, or an occurs-depending table' |

### ⚠ Gotchas

- USAGE 'GR4 = representation implementor-defined' is IMPRECISE: §2023:13.18.60.4 GR4 is the USAGE BINARY rule specifically ('Each implementor specifies the precise effect of the USAGE BINARY clause upon the alignment and representation...'). The general representation statement is GR2; the same implementor-defined language recurs per-usage in GR6 (COMPUTATIONAL), GR7 (DISPLAY char size/representation), GR8 (NATIONAL), GR9 (MESSAGE-TAG), GR10 (INDEX), GR11 (PACKED-DECIMAL). A Tier-C codec doc should cite GR2 + the per-usage GR for each usage it encodes, not GR4 alone.
- The SAME RECORD AREA rule is NOT its own §: it is Format 2 of §2023:12.4.6.4 'SAME clause'; §2023:12.4.6.4.4 is that clause's General rules subsection and GR2 is the record-area-format rule. The plan's citation '§2023:12.4.6.4.4 ... GR2' resolves correctly, but name it 'SAME clause GR2 (record-area format)'.
- REDEFINES SR12/14 do MORE than ban strong typing: they equally ban class object, message-tag, and pointer on both sides — these two SRs ARE the answer to the 'may a POINTER/OBJECT REFERENCE be redefined' question; there is no separate rule. RENAMES SR8 closes the RENAMES route, and USAGE §2023:13.18.60.3 SR14 (pointer/object/message-tag usable only as level-1 elementary or inside a STRONG typedef) closes the 'ordinary group containing a pointer' loophole — such a group cannot exist, so SR12/14's strong-group legs cover every containment case.
- REDEFINES GR1 is stated in BITS, not bytes ('starts at the first bit ... number of bits required') — bit items (USAGE BIT) redefinition must be bit-precise in a Tier-C codec.
- SR8 asymmetry: the redefinition MAY be larger than data-name-2 when data-name-2 is level 1 and not EXTERNAL; GR1 then grows the allocated area to the subject's size while references to data-name-2 keep the original size. A codec that sizes the byte[] from the level-01 record must take max(subject sizes), not the original record size.
- SR15 (alignment of subject must equal alignment of data-name-2) + NOTE 2 permits implementor-ADDITIONAL alignment requirements — relevant if the codec introduces alignment for BINARY/POINTER-adjacent layouts.
- SR5 ODO ban is BIDIRECTIONAL ('Neither the original definition nor the redefinition shall include an occurs-depending table') — reject when the ODO is in EITHER tree, not just data-name-2's. But per SR17 NOTE 3, REDEFINES IS legal in an entry SUBORDINATE to a variable-length group or dynamic-capacity table — do not over-reject.
- SR3 bans REDEFINES in FILE SECTION level-1 entries AND in any entry subordinate to an FD carrying a FORMAT clause; additionally §2023:13.18.24 FORMAT (line 18813) bans REDEFINES/RENAMES in record descriptions of a FORMAT-clause FD outright.
- POTENTIAL SPEC HOLE worth noting for Tier-C: SAME RECORD AREA GR2's 'implicit redefinition' is a different mechanism from the REDEFINES clause, so §2023:13.18.44.3 SR12/14 do not textually govern it. USAGE §2023:13.18.60.3 SR15 bans OBJECT REFERENCE from the file section, but I found NO explicit rule banning a level-1 USAGE POINTER record description in the file section — meaning pointer storage could in principle overlap via SAME RECORD AREA without violating any quoted rule. If the compiler bans pointers in the file section, that is an implementation choice, not a cited ISO rule (flag in the ledger rather than cite a §).
- Cross-reference hub: §2023:13.16.3 SR13 NOTE (line 17255) enumerates the related restriction sites — OCCURS SR19/23/33, PROPERTY SR5, REDEFINES SR13, SAME AS SR10, USAGE SR4/SR21 — useful checklist for the classifier.
- SAME AS interaction (§2023:13.18.49.4 GR1, line 21769): SAME AS copies the source description EXCLUDING its REDEFINES clause (among CONSTANT RECORD/EXTERNAL/GLOBAL/SELECT WHEN) — a SAME AS of a redefining item does NOT re-redefine.
- MOVE CORRESPONDING (line 27951): subordinate items with REDEFINES (or subordinate to one) are excluded from correspondence, but identifier-1 itself MAY have/inherit REDEFINES; compatibility determination (line 8364) likewise ignores REDEFINES-bearing subordinates.
