// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Values.Numeric;

/// <summary>
/// The size error condition (ISO/IEC 1989:2023 §2023:14.7.5) raised <i>during expression evaluation or a store</i>, a
/// zero divisor (case 2), an exponentiation-rule violation (case 1), a native or standard-decimal intermediate past
/// its range (cases 5/7, <c>CobolDec</c>'s decimal128 range check, <c>CobolNum.RescaleEscape</c>), a
/// PROHIBITED-inexact transfer or intermediate (§2023:14.7.4.3 GR7 / §2023:11.9.11.2 GR3d), a checked store past the receiver
/// (case 3). Two dispositions, decided by where it surfaces:
/// <list type="bullet">
///   <item>inside an arithmetic statement's checked shape, an ON SIZE ERROR phrase or EC-SIZE checking, the
///         statement's own <c>try/catch (CobolSizeError)</c> takes it: the phrase runs, or the EC-SIZE handling
///         sets the status and dispatches, the split being on the phrase itself:
///         §2023:14.7.5 rules 1-3 when "the size error condition exists and the SIZE ERROR phrase is specified", its
///         no-phrase rules 1-5 when it is not;</item>
///   <item>escaping, from a condition, a DISPLAY / function argument, a subscript, an INVOKE argument, or a
///         no-phrase arithmetic statement whose checking is off, it is the fatal exception condition §2023:14.7.5's
///         no-phrase rules name (EC-SIZE-OVERFLOW / -ZERO-DIVIDE / -exponentiation / -TRUNCATION, "processing
///         proceeds as specified in 14.6.13.1.3"), so it derives from <see cref="CobolFatalException"/>: a
///         statement compiled with that EC's checking enabled dispatches its USE F3 declarative or the enclosing
///         PERFORM's WHEN (§2023:14.6.13.1.3 #4/#5) else terminates the run unit (#7); with checking off it reaches
///         <c>ProgramTable.RunMain</c>'s boundary (#8, this implementation terminates loudly, "abnormal run-unit
///         termination: EC-SIZE-… (fatal): …", exit 1, never a raw CLR crash, which is what
///         <c>IF 10 ** 100000 &gt; 5</c> under STANDARD-DECIMAL would otherwise be).</item>
/// </list>
/// <para>COBOL-85 has no fatal size error: an arithmetic statement with no ON SIZE ERROR phrase leaves
/// "the values of the affected resultant identifiers" undefined and transfers control "to the end of the arithmetic
/// statement" (§1985:VI.6.4.2 p3), so at 85 such a statement takes the first disposition with no condition checked,
/// its catch takes every raise and the resultant keeps its content (<c>SizeErrorScope.EmitArith</c>,
/// <c>DialectBehavior.UnphrasedSizeErrorIsFatal</c>). The raise itself does not depend on the edition.</para>
/// <para><see cref="CobolFatalException.EcName"/> is the precise Table 13 level-3 EC-SIZE-* name (§2023:14.6.13.1.6): a zero divisor is
/// EC-SIZE-ZERO-DIVIDE; an exponentiation-rule violation EC-SIZE-EXPONENTIATION; the PROHIBITED-inexact
/// EC-SIZE-TRUNCATION; a range overflow EC-SIZE-OVERFLOW ("arithmetic overflow in calculation"). It is required:
/// there is no default name, because a defaulted EC-SIZE-OVERFLOW would let a raise latch the wrong level-3 name (a
/// PROHIBITED raise, say), so that a USE AFTER EC-SIZE-TRUNCATION declarative would never see it. Every raise site says
/// which Table 13 condition it is.</para>
/// <para>The name is written only here: the constructor is private, and every raise is one of the named
/// factories below, each of which carries its Table 13 name as an <see cref="ExceptionCatalog"/> constant. A raise site names
/// the condition (<see cref="Overflow"/>, <see cref="Truncation"/>, …), so a mistyped EC name does not compile; and a fact
/// several lanes raise has one wording here (<see cref="AlignmentTruncation"/>, <see cref="BeyondCarrier"/>,
/// <see cref="IntermediateOverflow"/>, <see cref="QuotientOverflow"/>), so its diagnosis reads the same in every lane.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class CobolSizeError : CobolFatalException
{
    private CobolSizeError(string detail, string ecName) : base(ecName, detail) { }

    /// <summary>EC-SIZE-OVERFLOW, §2023:14.7.5 case 5: an intermediate further from zero than its implementor-defined range
    /// (checked, DOC-A.1-179), in the words of <paramref name="detail"/>.</summary>
    internal static CobolSizeError Overflow(string detail) => new(detail, ExceptionCatalog.SizeOverflow);

    /// <summary>EC-SIZE-OVERFLOW, §2014:14.7.3.2 GR11a: the ROUNDED phrase's value is further from zero than an SDIDI holds.</summary>
    internal static CobolSizeError RoundedPastSdidi() =>
        new("the rounded value is further from zero than a standard-decimal intermediate data item permits "
            + "(ISO §2014:14.7.3.2 GR11a — EC-SIZE-OVERFLOW)", ExceptionCatalog.SizeOverflow);

    /// <summary>EC-SIZE-UNDERFLOW: a nonzero intermediate nearer to zero than its range (§2023:8.8.1.5.2 GR2).</summary>
    internal static CobolSizeError Underflow(string detail) => new(detail, ExceptionCatalog.SizeUnderflow);

    /// <summary>EC-SIZE-TRUNCATION: a value the receiving item, or the rounding mode, cannot keep (§2023:14.7.5 case 3,
    /// §2023:11.9.11.2 GR3d). Generated code raises it too: an edited receiver's checked store that has no SIZE ERROR flag
    /// to latch.</summary>
    /// <param name="detail">What happened, for the message.</param>
    [GeneratedCodeCallable]
    public static CobolSizeError Truncation(string detail) => new(detail, ExceptionCatalog.SizeTruncation);

    /// <summary>EC-SIZE-EXPONENTIATION, §2023:14.7.5 case 1. Raised only by <c>CobolPower</c>, the one owner of the
    /// §2023:8.8.1.2 rule-6 screen.</summary>
    internal static CobolSizeError Exponentiation(string detail) => new(detail, ExceptionCatalog.SizeExponentiation);

    /// <summary>A radix-point alignment to <paramref name="toScale"/> fraction digits past what the receiving item permits:
    /// §2023:14.7.5 case 3, EC-SIZE-TRUNCATION, the receiver unchanged. The one wording of the checked alignment of the
    /// scaled carrier, signed and unsigned (<c>CobolNum.RescaleChecked</c>, <c>CobolNum.RescaleCheckedU</c>).</summary>
    internal static CobolSizeError AlignmentTruncation(int toScale, CobolRounding mode) => mode == CobolRounding.Prohibited ? ProhibitedInexact()
        : Truncation($"radix point alignment to {toScale} fraction digits is further from zero "
            + "than permitted for the receiving data item (ISO §2023:14.7.5 GR3 — EC-SIZE-TRUNCATION; the "
            + "receiver is left unchanged)");

    /// <summary>A checked final transfer of <paramref name="value"/> (a phrase: "the product", "a float result") that no
    /// fixed-point receiver can hold because the <see cref="Int128"/> carrier cannot: §2023:14.7.5 case 3, EC-SIZE-TRUNCATION.
    /// The one raise of the value-past-the-carrier landing (<c>Int128Landing</c>) and of the float lane's
    /// (<c>CobolFloat.ToScaled</c>).</summary>
    internal static CobolSizeError BeyondCarrier(string value, CobolRounding mode) => mode == CobolRounding.Prohibited ? ProhibitedInexact()
        : Truncation($"{value} is further from zero than any fixed-point receiver permits (ISO §2023:14.7.5 "
            + "case 3 — EC-SIZE-TRUNCATION; the receiver is left unchanged)");

    /// <summary>An intermediate (<paramref name="what"/> says which, and past what) further from zero than the native carrier
    /// holds: §2023:14.7.5 case 5, EC-SIZE-OVERFLOW, checked because the implementor defines the intermediate's range to be
    /// checked (DOC-A.1-179). The one wording of the scaled, standard-decimal, float and 256-bit lanes' intermediate raise.</summary>
    internal static CobolSizeError IntermediateOverflow(string what) =>
        Overflow($"{what} (ISO §2023:14.7.5 GR5 — the implementor-defined intermediate range is checked, WiseOwl COBOL's conformance statement, DOC-A.1-179: "
            + "EC-SIZE-OVERFLOW)");

    /// <summary>A quotient past the native <see cref="Int128"/> carrier at its result scale (<see cref="IntermediateOverflow"/>):
    /// the scaled lane's division (<c>CobolNum</c>) and the standard-decimal one (<c>CobolDec</c>) raise this one.</summary>
    internal static CobolSizeError QuotientOverflow() =>
        IntermediateOverflow("the quotient exceeds the native Int128 carrier at the result scale");

    /// <summary>The COBOL-85 condition whose arithmetic expression raises a size error. A condition has no
    /// resultant identifier and no ON SIZE ERROR phrase, and COBOL-85 defines the size error condition only through "an
    /// arithmetic statement" (§1985:VI.6.4.2 p3) while the change record says "If a size error condition occurs and an ON SIZE
    /// ERROR phrase has not been specified, the program will continue" (§1985:B.2.2 item 45). So the run goes on, and the
    /// 1985 text gives the relation no value: determination (docs/conformance DOC-A.1-70), a relation or sign condition
    /// whose operand expression cannot be evaluated is FALSE (a relation that cannot be established, as an IEEE NaN comparison is). Evaluates <paramref name="condition"/>; a size error, the
    /// <see cref="OverflowException"/> a checked intermediate raises included (the same pair the no-phrase statement's catch
    /// takes, <c>SizeErrorScope.EmitArith</c>), answers false. Emitted only at an edition at which
    /// <c>DialectBehavior.UnphrasedSizeErrorIsFatal</c> is inactive.</summary>
    /// <param name="condition">Evaluates the condition.</param>
    [GeneratedCodeCallable]
    public static bool FalseWhenRaised(Func<bool> condition)
    {
        try { return condition(); }
        catch (CobolSizeError) { return false; }
        catch (OverflowException) { return false; }
    }

    /// <summary>Is this §2023:14.7.4.3 GR7's condition: ROUNDED MODE IS PROHIBITED and a value the resultant identifier
    /// cannot represent exactly (<see cref="ProhibitedInexact"/>)? The one fact the emitted code of an arithmetic
    /// statement with no SIZE ERROR phrase and checking off filters on: there the resultant is left unchanged and
    /// execution continues (docs/conformance DOC-A.1-70), while every other size error such a statement meets keeps
    /// its own disposition.</summary>
    [GeneratedCodeCallable]
    public bool IsProhibitedInexact { get; private init; }

    /// <summary>Does an arithmetic statement with no SIZE ERROR phrase take this condition: its name is one of <paramref name="names"/>, the conditions whose checking is enabled, or it
    /// is §2023:14.7.4.3 GR7's (<see cref="IsProhibitedInexact"/>), which keeps the resultant whether or not checking is enabled? The filter of the statement's catches.</summary>
    /// <param name="names">The exception-names (<see cref="ExceptionNameList"/>).</param>
    [GeneratedCodeCallable]
    public bool IsTakenBy(string names) => IsProhibitedInexact || ExceptionNameList.Contains(names, EcName);

    /// <summary>The one raise of §2023:14.7.4.3 rule 7: "If the PROHIBITED phrase is specified, and the
    /// arithmetic value cannot be represented exactly in the resultant identifier, the EC-SIZE-TRUNCATION exception
    /// condition is set to exist, the size error condition exists, and the content of the resultant identifier is
    /// unchanged". The rule is of the whole value: one farther from zero than the resultant permits (12345 into PIC 9(3)) is
    /// refused as an inexact one is, from the store's capacity test (<c>FixedPointStore.ExactOnly</c>, the value past the carrier's
    /// <see cref="BeyondCarrier"/> and <see cref="AlignmentTruncation"/>, and a numeric-edited image's Try format). Every final
    /// transfer that rounds raises it from its rounding decision, the scaled carrier's
    /// <c>RoundingRule</c> over <c>CobolNum.RoundDiv</c>, the SDIDI's <c>DecUnscaled.RoundFromRemainder</c>, a floating-point resultant's
    /// <see cref="FloatResultant"/> and a floating-point edited one's <c>CobolEdit</c> store, whether or not checking is
    /// enabled, because the rule does not depend on it: PROHIBITED is never a rounding direction, and no landing stores
    /// a value it cut (a Try form answers false instead).</summary>
    [GeneratedCodeCallable]
    public static CobolSizeError ProhibitedInexact() =>
        new("ROUNDED MODE IS PROHIBITED and the value cannot be represented exactly in the resultant identifier "
            + "(ISO §2023:14.7.4.3 GR7 — EC-SIZE-TRUNCATION; the resultant identifier is unchanged)", ExceptionCatalog.SizeTruncation)
        { IsProhibitedInexact = true };

    /// <summary>The one raise of INTERMEDIATE ROUNDING IS PROHIBITED, both standard modes' (§2023:11.9.11.2 GR3d for standard-decimal arithmetic,
    /// §2014:8.8.1.3.1.3.3 for the 32-digit intermediate of standard arithmetic): an intermediate value that "cannot be represented exactly" sets
    /// EC-SIZE-TRUNCATION to exist and "the results of the operation are undefined". It is not <see cref="ProhibitedInexact"/>: that rule is about the
    /// transfer of a value to a resultant identifier, which it leaves unchanged, while an operation whose result is undefined has no value for the statement to go
    /// on with, so unchecked it ends the run unit (determination D-FATAL-UNCHECKED, docs/conformance/3), whatever the ROUNDED phrase says.</summary>
    internal static CobolSizeError ProhibitedIntermediate() =>
        Truncation("INTERMEDIATE ROUNDING IS PROHIBITED and an intermediate value cannot be represented exactly in the standard "
            + "intermediate data item of the arithmetic in effect (ISO §2023:11.9.11.2 — EC-SIZE-TRUNCATION)");

    /// <summary>The zero divisor: §2023:14.7.5 case 2, "if the divisor in a divide operation or in a DIVIDE statement is
    /// zero", EC-SIZE-ZERO-DIVIDE by no-phrase rule 2 (a Fatal condition in Table 13). The one raise every value
    /// lane's quotient kernel throws (<c>CobolNum.Divide</c> for the scaled <see cref="Int128"/> carrier,
    /// <c>CobolFloat.Div</c> for binary64, <c>CobolDec.Div</c> for the standard-decimal intermediate), and it throws
    /// it whether or not checking is enabled: the condition exists either way, and only its disposition differs.
    /// With checking off and no SIZE ERROR phrase §2023:14.6.13.1.3 GR8 leaves that disposition to the implementor,
    /// and WiseOwl COBOL's (docs/conformance DOC-A.1-70) is that a quotient which cannot be formed has no value to store,
    /// so the run unit terminates abnormally naming the condition, from 2002; at COBOL-85 the statement
    /// ends and the program continues (§1985:VI.6.4.2 p3).</summary>
    public static CobolSizeError ZeroDivide() =>
        new("a zero divisor in a divide operation (ISO §2023:14.7.5 GR2)", ExceptionCatalog.SizeZeroDivide);

    /// <summary>The zero divisor (<see cref="ZeroDivide"/>) of a division that is part of a statement's initial evaluation, raised before the statement identifies a receiving item: the
    /// quotient itself is formed at each receiver's scale, and "Item identification for the receiving data items is done as each data item is accessed", after the evaluation
    /// (§2023:14.7.7 rule 4 a), b); §2014:14.7.6; §2002:14.6.6).</summary>
    /// <param name="divisor">The divisor, unscaled: the digits without the decimal point.</param>
    [GeneratedCodeCallable]
    public static void RequireDivisor(Int128 divisor)
    {
        if (divisor == 0) throw ZeroDivide();
    }

    /// <inheritdoc cref="RequireDivisor(Int128)"/>
    [GeneratedCodeCallable]
    public static void RequireDivisor(UInt128 divisor)
    {
        if (divisor == 0) throw ZeroDivide();
    }

    /// <inheritdoc cref="RequireDivisor(Int128)"/>
    [GeneratedCodeCallable]
    public static void RequireDivisor(CobolWide divisor)
    {
        if (divisor.Sign == 0) throw ZeroDivide();
    }

    /// <inheritdoc cref="RequireDivisor(Int128)"/>
    [GeneratedCodeCallable]
    public static void RequireDivisor(CobolExact divisor)
    {
        if (divisor.Sign == 0) throw ZeroDivide();
    }

    /// <summary>A value further from zero than a floating-point receiving item's format permits, with no SIZE ERROR
    /// phrase to offer: §2023:14.7.5 case 3, EC-SIZE-TRUNCATION by no-phrase rule 4, the float twin of the fixed-point
    /// receiver's raise (<c>FixedPointStore.StoreOrRaise</c>). The raise of the activating element's §2023:14.2.3 GR9/GR10
    /// crossing COMPUTE into a floating-point formal (<c>CobolArgAdapt.LandForFormal</c>). Where a nonzero value nearer to zero than the
    /// format permits is a size error too (<paramref name="underflowIsSizeError"/>, §2014:14.7.4 GR4, §2023:14.7.5 GR4; COBOL-2002 has
    /// no such rule), the message says so.</summary>
    /// <param name="single">Whether the receiving item is binary32, and not binary64.</param>
    /// <param name="underflowIsSizeError">Whether a nonzero value too near to zero for the item is a size error as
    /// well.</param>
    public static CobolSizeError FloatTruncation(bool single, bool underflowIsSizeError) =>
        new($"the value is further from zero{(underflowIsSizeError ? ", or nearer to it," : "")} than the {(single ? "binary32" : "binary64")} floating-point "
            + $"receiving item permits (ISO {(underflowIsSizeError ? "§2023:14.7.5 GR3, GR4" : "§2023:14.7.5 GR3")} — EC-SIZE-TRUNCATION)",
            ExceptionCatalog.SizeTruncation);
}
