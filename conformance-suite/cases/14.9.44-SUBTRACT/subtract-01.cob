      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb2144-subtract-from-two-giving
      *> rules: [FMT-14.9.44.2]
      *> portable: unverified
      *>---
      *> kb/Work PB2144 - the TO / FROM / BY / INTO operand of ADD, SUBTRACT, MULTIPLY and DIVIDE is
      *> one grammar rule (arithmeticPhraseOperand), so every shape a format does not print reaches
      *> the binder and draws the one named refusal, COBOL1689, at every verb.
      *> SUBTRACT Format 2 prints ONE `FROM {identifier-2 | literal-2}`; two FROM operands are a format
      *> violation. Before the fix this was a parse error (COBOL2269).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2144D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 6.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT A FROM 2 3 GIVING C
           STOP RUN.
      *>--- test
      *> id: l1_subtract_format1_initial_evaluation
      *> rules: [GR-14.9.44.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO §2023:14.9.44.4 GR1 (SUBTRACT statement, format 1) — the
      *> initial evaluation, and what is subtracted from what.  Four
      *> output lines, one per clause of the rule; native arithmetic
      *> is in effect (§2023:11.9.5.2 GR4 — no ARITHMETIC clause is as if
      *> NATIVE were written), and the standard-decimal half of the
      *> same rule is pinned by its sibling
      *> 2023/l1_subtract_format1_standard_decimal.
      *>
      *> LINE 1 (SUM) — "the initial evaluation consists of
      *> determining the value to be subtracted, which is literal-1 or
      *> the value of the data item referenced by identifier-1, OR IF
      *> MORE THAN ONE IS SPECIFIED, THE SUM OF SUCH OPERANDS.  The
      *> initial evaluation is subtracted from the value of the data
      *> item referenced by identifier-2".  1 + 2.5 = 3.5, formed
      *> once; §2023:14.7.7 rule 4b stores the one intermediate into each
      *> receiver left to right.  A = 100.00 - 3.5 = 96.50 and
      *> B = 200.00 - 3.5 = 196.50, displayed through PIC 999.99
      *> (§2023:14.6.8.2 GR5 -> §2023:13.18.40.5 GR4, where '.' is the
      *> SPECIAL insertion editing symbol — simple insertion is the
      *> closed set §2023:13.18.40.5 GR3 names, and '.' is not in it)
      *> as 096.50 and 196.50.  Composite of operands
      *> (SR1 a): 3 integer + 2 fraction digits, far inside §2023:14.7.7
      *> rule 2 a)'s 31.
      *>
      *> LINE 2 (ONCE) is the DISCRIMINATOR for "the SUM of such
      *> operands", which line 1 alone cannot supply: subtracting the
      *> two operands one after the other would reach the same answer
      *> there.  C is PIC 9(3) VALUE 10 and the operands are 0.4 and
      *> 0.4.  Per the rule the initial evaluation is 0.8 and C
      *> becomes 10 - 0.8 = 9.2; no ROUNDED phrase is written, so
      *> §2023:14.7.4.3 GR2 makes it "as if ROUNDED MODE IS TRUNCATION",
      *> and GR10 truncates toward zero, giving 9.  A statement that
      *> subtracted each operand in turn THROUGH THE RECEIVER would
      *> compute 10 - 0.4 = 9.6 -> 9, then 9 - 0.4 = 8.6 -> 8.
      *>
      *> LINE 3 (OVR) is the sending/receiving OVERLAP that §2023:14.7.7
      *> rule 4 a) and NOTE 3 fix: all item identification for the
      *> operands of the initial evaluation is done at the START of
      *> the statement, and "the results in the receiving operands are
      *> the same as if no receiving operand shared any part of its
      *> storage area with any sending operand".  E is both the sole
      *> sending operand and the FIRST receiver.  The initial
      *> evaluation is E's statement-start value 5, so E = 5 - 5 = 0
      *> and F = 10 - 5 = 5.  A compiler that re-read E after storing
      *> into it would leave F at 10.
      *>
      *> LINE 4 (MIN) pins the rule's last sentence — "The result of
      *> the subtraction from the value of each data item referenced
      *> by identifier-2 is equivalent to the result of the arithmetic
      *> expression (identifier-2 - initial-evaluation)" — i.e. the
      *> RECEIVER is the minuend, not the subtrahend.  H starts at 4
      *> and the initial evaluation is 10, so H = 4 - 10 = -6.  Only
      *> the SIGN can distinguish this from the reversed operand order
      *> (the magnitudes are equal), so H is described SIGN IS LEADING
      *> SEPARATE, where §2023:13.18.52.4 GR6 makes the sign a leading
      *> non-digit character position carrying the basic special
      *> character for negative: the four characters -006.  Reversed
      *> operands would print +006.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBF1NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 9(3)V99 VALUE 100.00.
       01 B  PIC 9(3)V99 VALUE 200.00.
       01 EA PIC 999.99.
       01 EB PIC 999.99.
       01 C  PIC 9(3) VALUE 10.
       01 E  PIC 9(3) VALUE 5.
       01 F  PIC 9(3) VALUE 10.
       01 H  PIC S9(3) SIGN IS LEADING SEPARATE VALUE 4.
       01  C-E PIC ZZ9.
       01  E-E PIC ZZ9.
       01  F-E PIC ZZ9.
       01  H-E PIC +999.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT 1 2.5 FROM A B
           MOVE A TO EA
           MOVE B TO EB
           DISPLAY "SUM A=" EA " B=" EB
           SUBTRACT 0.4 0.4 FROM C
           MOVE C TO C-E
           DISPLAY "ONCE C=" C-E
           SUBTRACT E FROM E F
           MOVE E TO E-E
           MOVE F TO F-E
           DISPLAY "OVR E=" E-E " F=" F-E
           SUBTRACT 10 FROM H
           MOVE H TO H-E
           DISPLAY "MIN H=" H-E
           EXIT PROGRAM.
       END PROGRAM L1SBF1NA.
      *>--- test
      *> id: l1_subtract_format1_standard_decimal
      *> rules: [GR-14.9.44.4-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.4 GR1, SECOND PARAGRAPH — the half of the format
      *> 1 rule that only exists under standard arithmetic: "When
      *> standard-decimal arithmetic, or standard-binary arithmetic is
      *> in effect, the result of the initial evaluation is equivalent
      *> to the result of the arithmetic expression
      *> (operand-11 + operand-12 + … + operand-1n) … The result of
      *> the subtraction from the value of each data item referenced
      *> by identifier-2 is equivalent to the result of the arithmetic
      *> expression (identifier-2 - initial-evaluation)".
      *> ARITHMETIC IS STANDARD-DECIMAL puts that mode in effect
      *> (§2023:8.8.1.5.1); the NATIVE half of the same rule is pinned by
      *> 2023/l1_subtract_format1_initial_evaluation, whose four lines
      *> these four mirror statement for statement.  The two modes
      *> must agree here, and that agreement is the point: the rule
      *> defines the standard-arithmetic result AS an expression, so
      *> the mode may change how the intermediate is carried but not
      *> what value reaches the receivers.
      *> STANDARD-BINARY, the rule's other named mode, is a declared
      *> non-support (owner decision D13 / the PB260-PB261 family) and
      *> is deliberately not exercised here.
      *>
      *> EVERY VALUE IS EXACT IN THE MODE'S OWN ARITHMETIC, so nothing
      *> below depends on a rounding choice: §2023:8.8.1.5.1 defines
      *> standard-decimal as ISO/IEC 60559 decimal128, and 1, 2.5,
      *> 0.4, 100.00, 200.00, 5 and 10 are all exactly representable
      *> decimals whose sums and differences are exact.
      *>
      *> SUM  — initial evaluation 1 + 2.5 = 3.5, formed once and
      *>        stored into each receiver left to right (§2023:14.7.7 rule
      *>        4 b): A = 100.00 - 3.5 = 96.50, B = 200.00 - 3.5 =
      *>        196.50, shown through PIC 999.99.
      *> ONCE — the discriminator for "the SUM of such operands":
      *>        C = 10 - (0.4 + 0.4) = 9.2, and with no ROUNDED phrase
      *>        §2023:14.7.4.3 GR2/GR10 truncate toward zero into PIC 9(3)
      *>        -> 009.  Subtracting the operands one at a time
      *>        through the receiver would give 008.
      *> OVR  — §2023:14.7.7 GR4a and NOTE 3: E is both the sending
      *>        operand and the first receiver, and the results are as
      *>        if no receiver shared storage with a sender, so
      *>        E = 5 - 5 = 0 and F = 10 - 5 = 5.
      *> MIN  — (identifier-2 - initial-evaluation) puts the RECEIVER
      *>        on the left: H = 4 - 10 = -6.  Only the sign separates
      *>        this from the reversed order, so H carries SIGN IS
      *>        LEADING SEPARATE (§2023:13.18.52.4 GR6 — a leading non-digit
      *>        character position holding the basic special character
      *>        for negative) and prints -006.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBF1SD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 9(3)V99 VALUE 100.00.
       01 B  PIC 9(3)V99 VALUE 200.00.
       01 EA PIC 999.99.
       01 EB PIC 999.99.
       01 C  PIC 9(3) VALUE 10.
       01 E  PIC 9(3) VALUE 5.
       01 F  PIC 9(3) VALUE 10.
       01 H  PIC S9(3) SIGN IS LEADING SEPARATE VALUE 4.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT 1 2.5 FROM A B
           MOVE A TO EA
           MOVE B TO EB
           DISPLAY "SUM A=" EA " B=" EB
           SUBTRACT 0.4 0.4 FROM C
           DISPLAY "ONCE C=" C
           SUBTRACT E FROM E F
           DISPLAY "OVR E=" E " F=" F
           SUBTRACT 10 FROM H
           DISPLAY "MIN H=" H
           GOBACK.
       END PROGRAM L1SBF1SD.
      *>--- test
      *> id: pb228_subtract_standard_decimal_order
      *> rules: [GR-14.9.44.4-1, GR-14.9.44.4-2]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.4 GR1 and GR2, SECOND PARAGRAPH of each - the
      *> SUBTRACT twins of the ADD rules 2014/pb228_add_standard_decimal
      *> pins (kb/Work PB228's sibling sweep). GR1: "the result of the
      *> initial evaluation is equivalent to the result of the
      *> arithmetic expression (operand-11 + operand-12 + ... +
      *> operand-1n)", and each receiver's result is "(identifier-2 -
      *> initial-evaluation)". GR2: "(operand-2 - (operand-11 +
      *> operand-12 + ... + operand-1n))" - the subtrahends are summed
      *> FIRST, then taken from operand-2 in one subtraction.
      *> 2023/l1_subtract_format1_standard_decimal pins GR1 with values
      *> that are exact in every order; this golden is the one whose
      *> answer depends on the grouping. STANDARD-BINARY is a declared
      *> non-support (docs/CONFORMANCE.md A.3) and is not exercised.
      *>
      *> An SDIDI holds 34 decimal digits (§2023:8.8.1.5.2), each operation
      *> is a correctly rounded decimal128 one (§2023:8.8.1.5.3), rounding
      *> NEAREST-AWAY-FROM-ZERO when no INTERMEDIATE ROUNDING clause is
      *> written (§2023:11.9.11.2 GR3a); stores truncate (§2023:14.7.4.3 GR2).
      *> X = 10**30, Y = -(10**30), Z = 0.0004: X + Z needs 35 digits
      *> and rounds to X, so the sum (X + Z) + Y is 0, not 0.0004.
      *>
      *> FROM   SUBTRACT X Z Y FROM R (R = 0.0008): initial evaluation
      *>        (X + Z) + Y = 0, so R = 0.0008 - 0 = 0.0008. Native
      *>        exact arithmetic gives 0.0004, and so does taking the
      *>        operands from R one at a time, ((R - X) - Z) - Y,
      *>        whose every step fits in 34 digits and is exact.
      *> GIVING SUBTRACT X Z Y FROM W GIVING G (W = 0.0008): the
      *>        rule's grouping gives 0.0008; native arithmetic and a
      *>        left-to-right ((W - X) - Z) - Y both give 0.0004.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB228SSD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X  PIC S9(31) VALUE  1000000000000000000000000000000.
       01 Y  PIC S9(31) VALUE -1000000000000000000000000000000.
       01 Z  PIC SV9(4) VALUE 0.0004.
       01 R  PIC 9V9(4) VALUE 0.0008.
       01 W  PIC 9V9(4) VALUE 0.0008.
       01 G  PIC 9V9(4).
       01 ED PIC 9.9999.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT X Z Y FROM R
           MOVE R TO ED
           DISPLAY "FROM   R=" ED
           SUBTRACT X Z Y FROM W GIVING G
           MOVE G TO ED
           DISPLAY "GIVING G=" ED
           GOBACK.
       END PROGRAM PB228SSD.
      *>--- test
      *> id: l1-subtract-sr2-format2-minuend-alphanumeric
      *> rules: [SR-14.9.44.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.3 SR2 (FORMATS 1 AND 2) — "Identifier-1 and
      *> identifier-2 shall reference numeric data items."
      *> THE FORMAT-2 IDENTIFIER-2 ARM.  SR2's heading names FORMATS 1
      *> AND 2, and identifier-2 is not the same POSITION in the two:
      *> in format 1 it is the in-place RECEIVER, while in format 2's
      *> `SUBTRACT … FROM {identifier-2 | literal-2} GIVING …`
      *> (§2023:14.9.44.2) it is the SENDING minuend.  XM is described
      *> PIC X(4), which §2023:8.5.2.3 makes a data item of category
      *> ALPHANUMERIC and which §2023:8.5.2.12's closed list of numeric data
      *> items does not contain, so `SUBTRACT 1 FROM XM GIVING G`
      *> violates SR2 at that third position.
      *> Literal-1 is the numeric literal 1, so SR3 holds; G is
      *> PIC 9(4), a category SR4 admits outright.  Neither can be the
      *> reason for the rejection.
      *> WHY THE OTHER TWO SR2 FIXTURES DO NOT COVER IT.  SR2's two
      *> identifiers occupy THREE positions and they reach the binder
      *> by THREE different paths: the operand-list walk
      *> (negative/l1-subtract-sr2-sending-alphanumeric), the receiver
      *> screen (negative/l1-subtract-sr2-receiver-numeric-edited) and
      *> the FROM-phrase expression bind (this one).  The grammar's
      *> `subtractFromOperand` takes its FIRST alternative, so a data
      *> reference in the FROM slot parses as a RECEIVER shape even in
      *> format 2 — a screen written for the other two arms misses this
      *> one silently, which is this repository's most reproducible
      *> defect shape.
      *> Reject-at names every edition: SR2 carries no edition
      *> condition and the screen it drives has no edition axis.
      *> NOTE ON THE DIAGNOSTIC.  As with the sending arm, the compiler
      *> reports this through the §2023:8.8.1.1 operand-class screen
      *> (COBOL0844) rather than by SR2's number; the REJECTION is
      *> what SR2 obliges.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBSR2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XM PIC X(4) VALUE "0020".
       01 G  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT 1 FROM XM GIVING G.
           STOP RUN.
      *>--- test
      *> id: l1-subtract-sr2-receiver-numeric-edited
      *> rules: [SR-14.9.44.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.3 SR2 (FORMATS 1 AND 2) — "Identifier-1 and
      *> identifier-2 shall reference numeric data items."
      *> THE RECEIVING ARM, and the axis that separates SR2 from SR4.
      *> In format 1 identifier-2 is the in-place receiver.  NE is
      *> described PIC ZZZ9, which §2023:8.5.2.13 makes "a data item of
      *> category numeric-edited … referred to as a numeric-edited
      *> data item"; §2023:8.5.2.12's closed list of what is a numeric data
      *> item does not contain it.  SR2 says NUMERIC, full stop, so
      *> `SUBTRACT 1 FROM NE` is illegal.
      *> THE DERIVATION IS INTERNAL TO THE CLAUSE AND NEEDS NO OTHER
      *> AUTHORITY: SR4, three rules later in the same syntax-rule
      *> list, says "Identifier-3 shall reference a numeric data item
      *> OR A NUMERIC-EDITED DATA ITEM" for the GIVING resultant.  A
      *> standard that spells the second category out at SR4 and omits
      *> it at SR2 has excluded it at SR2.  The positive control for
      *> the admitting side is 2023/l1_subtract_giving_resultant_-
      *> categories, whose `SUBTRACT 1 FROM 20 GIVING G NE` stores
      *> into this very PICTURE and must COMPILE AND RUN.
      *> Its sibling arms are
      *> negative/l1-subtract-sr2-sending-alphanumeric (format 1's
      *> identifier-1) and
      *> negative/l1-subtract-sr2-format2-minuend-alphanumeric
      *> (format 2's SENDING identifier-2, which SR2's "FORMATS 1
      *> AND 2" heading also governs).
      *> Reject-at names every edition: SR2 carries no edition
      *> condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBSR2B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 20 TO NE.
           SUBTRACT 1 FROM NE.
           STOP RUN.
      *>--- test
      *> id: l1-subtract-sr2-sending-alphanumeric
      *> rules: [SR-14.9.44.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.3 SR2 (FORMATS 1 AND 2) — "Identifier-1 and
      *> identifier-2 shall reference numeric data items."
      *> THE SENDING ARM.  In format 1 identifier-1 is the subtrahend,
      *> and XA is described PIC X(4).  §2023:8.5.2.12 enumerates what is a
      *> data item of category numeric and closes with "Such an item
      *> is referred to as a numeric data item"; an alphanumeric
      *> PICTURE is on no line of that list, so XA is not a numeric
      *> data item and `SUBTRACT XA FROM N` violates SR2.  The
      *> receiver N is PIC 9(4), so the receiving half of the same
      *> rule is satisfied and cannot be the reason for the
      *> rejection.
      *> Its sibling arms are
      *> negative/l1-subtract-sr2-receiver-numeric-edited (format
      *> 1's in-place identifier-2) and
      *> negative/l1-subtract-sr2-format2-minuend-alphanumeric
      *> (format 2's SENDING identifier-2).  SR2 heads FORMATS 1
      *> AND 2, so its two identifiers occupy THREE positions on
      *> three different binder paths, and this repository's most
      *> reproducible defect shape is a dispatch of which only one
      *> arm was ever fixed.
      *> Reject-at names every edition: SR2 carries no edition
      *> condition and the screen it drives has no edition axis.
      *> NOTE ON THE DIAGNOSTIC.  The compiler reports this through
      *> the §2023:8.8.1.1 operand-class screen (COBOL0844) rather than
      *> by SR2's number; the REJECTION is what SR2 obliges, and
      *> §2023:8.8.1.1 is co-extensive with SR2 in a sending position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBSR2A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X(4) VALUE "0012".
       01 N  PIC 9(4) VALUE 50.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT XA FROM N.
           STOP RUN.
      *>--- test
      *> id: l1-subtract-sr3-literal1-nonnumeric
      *> rules: [SR-14.9.44.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.3 SR3 (FORMATS 1 AND 2) — "Literal-1 and
      *> literal-2 shall be numeric literals."
      *> THE LITERAL-1 ARM.  In format 1 literal-1 is the subtrahend,
      *> and "12" is written as an alphanumeric literal, not a numeric
      *> one, so `SUBTRACT "12" FROM N` violates SR3.  Its digits
      *> being decimal is exactly the trap: SR3 constrains the KIND of
      *> literal written, not what its characters happen to look like,
      *> so a compiler that de-quoted the string and computed 38 would
      *> be accepting source the standard forbids.
      *> The receiver N is PIC 9(4) so SR2's receiving half holds and
      *> cannot be the reason for the rejection.
      *> Its literal-2 sibling is
      *> negative/l1-subtract-sr3-literal2-nonnumeric — SR3 names TWO
      *> literal positions in two different formats, and only fixing
      *> one arm of a two-arm rule is this repository's most
      *> reproducible defect shape.
      *> ⚠ SR3 STILL ADMITS ONE FIGURATIVE IN THIS VERY SLOT, AND
      *> THE LICENCE IS NOT §2023:8.8.1.1.  Format 1's subtrahend slot is
      *> `{identifier-1 | literal-1}` (§2023:14.9.44.2), not
      *> arithmetic-expression-1, so §2023:8.8.1.1 — which says what an
      *> ARITHMETIC EXPRESSION may be built from — does not govern
      *> it.  The clause that does is §2023:8.3.3.6.3 SR1a: "If the
      *> literal is restricted to a numeric literal, the only
      *> figurative constant permitted is ZERO (ZEROS, ZEROES)
      *> without the ALL phrase."  SR3 restricts literal-1 to a
      *> numeric literal, so `SUBTRACT ZERO FROM N` is legal and
      *> must NOT be caught by whatever screen rejects the line
      *> below, while `SUBTRACT ALL ZEROS FROM N` is outside the
      *> admission SR1 a) grants, the ALL phrase being excluded by
      *> name.  (§2023:8.8.1.1 describes only WHICH SCREEN this compiler
      *> happens to report the rejection through — never the
      *> licence.)
      *> Reject-at names every edition: SR3 carries no edition
      *> condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBSR3A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 50.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT "12" FROM N.
           STOP RUN.
      *>--- test
      *> id: l1-subtract-sr3-literal2-nonnumeric
      *> rules: [SR-14.9.44.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.3 SR3 (FORMATS 1 AND 2) — "Literal-1 and
      *> literal-2 shall be numeric literals."
      *> THE LITERAL-2 ARM.  Literal-2 exists only in format 2, the
      *> `SUBTRACT … FROM {identifier-2 | literal-2} GIVING …` shape
      *> of §2023:14.9.44.2, where it is the MINUEND.  "20" is written as
      *> an alphanumeric literal, so `SUBTRACT 1 FROM "20" GIVING G`
      *> violates SR3.  As with the literal-1 arm, the digits being
      *> decimal is the trap and not the licence.
      *> G is PIC 9(4), a category the GIVING resultant rule SR4
      *> admits outright, so SR4 cannot be the reason for the
      *> rejection and literal-1 (the numeric literal 1) satisfies the
      *> other half of SR3 — the only rule broken is SR3 at
      *> literal-2.
      *> Its literal-1 sibling is
      *> negative/l1-subtract-sr3-literal1-nonnumeric; the two
      *> positions reach the binder by DIFFERENT paths (the operand
      *> list versus the FROM phrase), which is why one fixture cannot
      *> stand for both.
      *> Reject-at names every edition: SR3 carries no edition
      *> condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBSR3B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT 1 FROM "20" GIVING G.
           STOP RUN.
      *>--- test
      *> id: l1-subtract-sr4-giving-alphanumeric
      *> rules: [SR-14.9.44.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.3 SR4 (FORMAT 2) — "Identifier-3 shall reference
      *> a numeric data item or a numeric-edited data item."
      *> THE REJECTING HALF of a two-category admission.  XG is
      *> described PIC X(4), which §2023:8.5.2.3 makes a data item of
      *> category ALPHANUMERIC; it is on neither §2023:8.5.2.12's list of
      *> numeric data items nor §2023:8.5.2.13's list of numeric-edited
      *> ones, so it is outside both alternatives SR4 offers and
      *> `SUBTRACT 1 FROM 20 GIVING XG` is illegal.
      *> Literal-1 and literal-2 are numeric literals, so SR3 holds
      *> and cannot be the reason for the rejection; the only rule
      *> broken is SR4.
      *> The ADMITTING half is 2023/l1_subtract_giving_resultant_-
      *> categories, which stores the same value through BOTH
      *> categories SR4 does name and must COMPILE AND RUN.  The pair
      *> is what makes this a test of SR4's boundary rather than of a
      *> blanket receiver screen.
      *> Reject-at names every edition: SR4 carries no edition
      *> condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBSR4N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XG PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT 1 FROM 20 GIVING XG.
           STOP RUN.
      *>--- test
      *> id: l1_subtract_giving_resultant_categories
      *> rules: [SR-14.9.44.3-4]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.44.3 SR4 (FORMAT 2) — "Identifier-3 shall reference
      *> a numeric data item or a numeric-edited data item."  BOTH
      *> categories the rule admits are stored into by ONE statement,
      *> so the golden pins the admission itself and not merely that
      *> GIVING works: `SUBTRACT 1 FROM 20 GIVING G NE` writes the one
      *> result through a numeric identifier-3 (G, PIC 9(4)) and a
      *> numeric-edited identifier-3 (NE, PIC ZZZ9), and the two
      *> printed images differ, which is what proves the second
      *> category was taken through the editing path rather than
      *> stored as raw digits.
      *>
      *> EVERY EXPECTED CHARACTER IS DERIVED FROM THE RULE TEXT.
      *> §2023:14.9.44.4 GR2 (format 2): the initial evaluation is
      *> literal-1 = 1; that value is subtracted from literal-2 = 20;
      *> "The result is stored as the new value of the data item
      *> referenced by identifier-3", i.e. 19.  §2023:14.7.7 rule 4b: the
      *> one intermediate is stored into each resulting data item in
      *> the left-to-right order written, so BOTH receivers get 19.
      *>   G  — §2023:14.6.8.2 GR4: a fixed-point numeric receiver takes
      *>        the value aligned by decimal point "with zero fill or
      *>        truncation on either end as required" -> 0019.
      *>   NE — §2023:14.6.8.2 GR5 sends a fixed-point numeric-edited
      *>        receiver to §2023:13.18.40's editing rules; §2023:13.18.40.5
      *>        rule 7 makes 'Z' the zero-suppression-with-replacement
      *>        symbol whose replacement character is the space, and
      *>        7 a) puts that replacement into every position
      *>        preceding "the first nonzero numeric character in the
      *>        item".  The four digit positions hold 0 0 1 9 and the
      *>        first three are 'Z', so positions 1 and 2 become
      *>        spaces and the result is the four characters
      *>        space-space-1-9.
      *> The brackets round NE exist so its LEADING spaces survive the
      *> corpus runner's per-line trailing-space trim.
      *>
      *> Its rejecting twin is
      *> negative/l1-subtract-sr4-giving-alphanumeric (PIC X(4), in
      *> neither category), and its distinguishing sibling is
      *> negative/l1-subtract-sr2-receiver-numeric-edited: the SAME
      *> PIC ZZZ9 item that SR4 admits HERE is barred by SR2 at the
      *> in-place FROM receiver.  That contrast is the whole content
      *> of SR4's second alternative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBGIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G  PIC 9(4).
       01 NE PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT 1 FROM 20 GIVING G NE.
           DISPLAY "G=" G
           DISPLAY "NE=[" NE "]"
           GOBACK.
       END PROGRAM L1SBGIV.
      *>--- test
      *> id: l1_subtract_corr_word_equivalence
      *> rules: [SR-14.9.44.3-5]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.44.3 SR5 (FORMAT 3) — "The words CORR and
      *> CORRESPONDING are equivalent."
      *> ⛔ THE RULE IS ABOUT THE TWO SPELLINGS, SO THE GOLDEN WRITES
      *> BOTH.  A fixture that spells only one of them cannot
      *> distinguish "CORR and CORRESPONDING are equivalent" from
      *> "only the word I happened to write is implemented", which is
      *> the entire content of SR5; the two statements below are
      *> IDENTICAL apart from the word, and run over two receiving
      *> groups seeded identically, so any difference in the printed
      *> lines is a difference the standard forbids.
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULE TEXT.  §2023:14.7.6 pairs
      *> P with P and Q with Q — same data-name, same qualifiers up to
      *> but not including the two group operands, both members
      *> numeric (its rule 3), no OCCURS / REDEFINES / RENAMES.
      *> §2023:14.9.44.4 GR3: "data items in identifier-4 are subtracted
      *> from and stored in corresponding items in identifier-5".
      *> §2023:14.9.44.4 GR5: "The results are the same as if the user had
      *> referred to each pair of corresponding identifiers in
      *> separate SUBTRACT statements."  Hence P: 10 - 03 = 07 and
      *> Q: 20 - 07 = 13, into PIC 9(2) receivers (§2023:14.6.8.2 GR4,
      *> aligned with zero fill) -> 07 and 13 for EACH spelling.
      *> The values are chosen so the two members differ from one
      *> another, so a fixture that matched only the first pair, or
      *> that crossed the pairs, would not print 713.
      *> The receivers are copied to unqualified items before DISPLAY
      *> only to keep the printed line free of qualification syntax;
      *> a PIC 9(2) to PIC 9(2) move is an identity transfer under
      *> §2023:14.6.8.2 GR4 and adds nothing to the derivation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SBCORW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 P PIC 9(2) VALUE 03.
          05 Q PIC 9(2) VALUE 07.
       01 D1.
          05 P PIC 9(2) VALUE 10.
          05 Q PIC 9(2) VALUE 20.
       01 D2.
          05 P PIC 9(2) VALUE 10.
          05 Q PIC 9(2) VALUE 20.
       01 A1 PIC 9(2).
       01 B1 PIC 9(2).
       01 A2 PIC 9(2).
       01 B2 PIC 9(2).
       01  A1-E PIC Z9.
       01  B1-E PIC Z9.
       01  A2-E PIC Z9.
       01  B2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           SUBTRACT CORRESPONDING SRC FROM D1.
           SUBTRACT CORR SRC FROM D2.
           MOVE P OF D1 TO A1.
           MOVE Q OF D1 TO B1.
           MOVE P OF D2 TO A2.
           MOVE Q OF D2 TO B2.
           MOVE A1 TO A1-E
           MOVE B1 TO B1-E
           DISPLAY "LONG=" A1-E B1-E
           MOVE A2 TO A2-E
           MOVE B2 TO B2-E
           DISPLAY "SHORT=" A2-E B2-E
           EXIT PROGRAM.
       END PROGRAM L1SBCORW.
