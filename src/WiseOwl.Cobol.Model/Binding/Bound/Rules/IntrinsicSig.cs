// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>
/// One catalog row (deep-dive D2 — the SINGLE source of result-category truth). <paramref name="Arguments"/> is the ONE
/// declaration of the function's §15.x.3 argument rules, position by position (<see cref="ArgSchema"/>, an <see cref="ArgClass"/> per
/// position), which the class screen, the binder's bespoke arms (the MAX/MIN polymorphism, the locale-name position) and the
/// FLAG-NATIVE-ARITHMETIC pass all ask; a function whose argument rule is no class rule says why instead
/// (<see cref="ArgumentRule.Unscreened"/>). It is a required column, so a function added to the catalog states which.
/// <paramref name="DomainRule"/> is the COBOL-2023 rule of the row's <see cref="IntrinsicDomain"/>
/// and <paramref name="DomainRule1989"/> the NUMBER of the 1989 amendment's rule (the <c>n</c> of §1989:A.2.x.3 ARn; the paragraph x is
/// <see cref="IntrinsicCatalog.Paragraph1989"/>'s, never written here), the run-time screen's message citing the
/// compilation's edition's through <c>IntrinsicCitations.DomainRule</c>; <c>IntrinsicArgumentDomainDriftTests</c>
/// reads both from their texts. The D8 edition window is no column of the row: it is <see cref="IntrinsicFunctionNames"/>'s, the list of
/// the function names by edition that the front end reads too, and <see cref="Window"/> carries it (enforced by the binder
/// against <c>--std</c> with a per-edition diagnostic). <paramref name="ValueSource"/> says what fixes the returned value
/// (<see cref="IntrinsicValueSource"/>).
/// <para>⛔ THE ROW NAMES NO RUNTIME MEMBER. The function's identity is <see cref="Id"/>, and every
/// consumer keys on it: the bound layer's carrier rules (<c>IntrinsicCarrierRules</c>, <c>FunctionValueLane</c>) and the backend's
/// arms (<c>IntrinsicRenderer</c>, <c>FunctionDeviceText</c>), which name each body they emit through the <c>nameof</c>-anchored <c>IntrinsicBody</c> constants.</para>
/// </summary>
public readonly record struct IntrinsicSig(
    IntrinsicType Type, IntrinsicArity Arity, int MinArgs, int MaxArgs,
    IntrinsicBind Bind,
    ArgumentRule Arguments,
    IntrinsicResultRule Result = IntrinsicResultRule.Fixed,
    IntrinsicDomain Domain = IntrinsicDomain.None, string? DomainRule = null, int? DomainRule1989 = null,
    FunctionDeviceForm DeviceForm = FunctionDeviceForm.Value, int DeviceDigits = 0,
    IntrinsicResultLength Length = default,
    IntrinsicValueSource ValueSource = IntrinsicValueSource.Arguments,
    string? ArgumentsIntroducedBy = null)
{
    /// <summary>The function the row is of, set where the catalog takes the row.</summary>
    public IntrinsicFunction Id { get; init; }

    /// <summary>The function's argument schema, or <see langword="null"/> for a function whose argument rule is no class rule at all
    /// (<see cref="ArgumentRule.Unscreened"/>).</summary>
    public ArgSchema? Schema => (Arguments as ArgumentRule.Screened)?.Schema;

    /// <summary>Is operand position <paramref name="position"/> (0-based, the schema's operand convention) of
    /// the function a §2023:15.3 type-6 position — "An arithmetic expression that will always result in
    /// an integer value or an integer data item shall be specified" — on a SPEC-VERIFIED schema? The renderer's
    /// type-6 intake keys on it (<c>IntrinsicRenderer.RawArg</c>), so it fails CLOSED: a false here leaves the operand as it stands. A function with no schema and a position
    /// its schema does not describe answer false.</summary>
    public bool IsIntegerPosition(int position) =>
        Schema?.At(position) is { Class: ArgClass.Integer };

    /// <summary>⛔ IS WRITTEN ARGUMENT <paramref name="written"/> (0-based, as the parse tree numbers it) OF THE <paramref name="count"/>
    /// ARGUMENTS OF A CALL OF THE FUNCTION AN OPERAND OF ARITHMETIC — the question the FLAG-85 e and FLAG-NATIVE-ARITHMETIC
    /// detectors ask of an intrinsic argument (§2002:7.2.11.3 GR4e "an intrinsic function that allows multiple arithmetic expressions
    /// as arguments"; §2002:8.8.1.3 "an operand in an arithmetic expression, an arithmetic statement, the SUM clause, or certain
    /// integer and numeric functions"). Read from the function's ONE
    /// schema: a numeric, integer or polymorphic position. The ALGEBRAIC family's numeric data item is NO arithmetic operand:
    /// §2002:8.8.1.3 makes an item an operand of "certain integer and numeric functions", the ones §2002:15.3.1 says
    /// "contain one or more equivalent arithmetic expressions", and §2002:15.33.3 RV1 gives HIGHEST-ALGEBRAIC none: it returns "the positive algebraic
    /// value of greatest magnitude that may be represented in argument-1", read from the PICTURE, with no operation on the item's value. A
    /// function with no schema (<see cref="ArgumentRule.Unscreened"/>: LENGTH, BYTE-LENGTH, CONVERT, the repertoire pair,
    /// MODULE-NAME, the EXCEPTION-FILE pair) and a position the schema does not describe answer false.</summary>
    public bool FlagsAsArithmetic(int written, int count) =>
        Schema?.WrittenAt(written, count) is
            { Class: ArgClass.Numeric or ArgClass.Integer or ArgClass.Polymorphic };

    /// <summary>Is the function of the §2023:15.4.1 floating-math family, which computes in binary64 (<see cref="NumericProfile.Family"/>)?</summary>
    internal bool IsOfTheBinary64Family => NumericProfiles.Of(Id)?.Family is NativeFamily.Binary64;

    /// <summary>The function's name as the standard spells it, for a message.</summary>
    public string Name => IntrinsicFunctionNames.NameOf(Id);

    /// <summary>⛔ DOES THE FUNCTION'S DEFINITION AT <paramref name="edition"/> PERMIT ARGUMENTS — the precondition of
    /// §2023:8.4.3.2.3 SR6 (§2002:8.4.2.2.2 SR4, §2014:8.4.2.2.2 SR6), under which the '(' after the name is ALWAYS the argument
    /// list. The DEFINITION is the edition's: a function whose arguments a later edition added (<see cref="ArgumentsIntroducedBy"/>,
    /// the construct row that introduced them: EXCEPTION-FILE's and EXCEPTION-FILE-N's file-connector argument, new in 2023,
    /// §2023:15.28.2, where §2002:15.23.1 and §2014:15.25.1 print no argument) takes none below that edition, so there
    /// <c>FUNCTION EXCEPTION-FILE (1:2)</c> is a reference-modified function-identifier.</summary>
    public bool PermitsArgumentsAt(EditionInfo edition) =>
        MaxArgs > 0 && (ArgumentsIntroducedBy is null || ConstructRegistry.IsAvailable(edition, ArgumentsIntroducedBy));

    /// <summary>Is the function an intrinsic-function-name of the edition <paramref name="dialectLevel"/> — inside
    /// its D8 window (<see cref="Window"/>)? The REPOSITORY's <c>FUNCTION ALL
    /// INTRINSIC</c> list is the §2023:8.11 names OF THAT EDITION: Annex E.2 item 13 names seven functions whose names
    /// it prohibits as user-defined words only from 2023 on.</summary>
    public bool IsDefinedAt(int dialectLevel) => Window.IsInForceAt(dialectLevel);

    /// <summary>The function's D8 edition window (<see cref="IntrinsicFunctionNames.WindowOf"/>, set where the catalog takes the row): the
    /// availability and the verdict the binder's edition gate reports (COBOL1502 / COBOL1503, at the severity every windowed catalog
    /// shares) are the window's, never a comparison written here.</summary>
    public EditionWindow Window { get; init; }

    /// <summary>The edition that introduced the function (85 = the 1989 Intrinsic Function Module amendment, part of the CCVS-85 corpus).</summary>
    public int IntroducedIn => Window.IntroducedIn;

    /// <summary>The edition that removed the function, or null: no edition has removed one.</summary>
    public int? RemovedIn => Window.RemovedIn;

    /// <summary>The row's argument-domain rule (<see cref="Domain"/>) as the run-time screen's message cites it at <paramref name="edition"/>,
    /// through the one citation path of an intrinsic argument rule (<see cref="IntrinsicCitations.DomainRule"/>). The
    /// back end asks the row, the fact it already reads, rather than the binder's citation class (DESIGN-architecture-review §8.1).</summary>
    public string DomainRuleAt(EditionInfo edition) => IntrinsicCitations.DomainRule(edition, this);


    /// <summary>Does the function's DEFINITION "permit an argument to be repeated a variable number of times"
    /// (ISO §2023:15.3 — the precondition for the ALL subscript in an argument)? True exactly when the
    /// §15.x.2 general format carries an ellipsis (<c>{ argument-1 } …</c>, <c>argument-2 …</c>, <c>[ argument-2 ] …</c>),
    /// which is the same fact the row's UNBOUNDED <see cref="MaxArgs"/> records — the equivalence is pinned against
    /// the spec's formats by <c>IntrinsicRepeatedArgumentDriftTests</c>, so this is a derivation, not a second column.
    /// (CONVERT and FIND-STRING are Variadic through their PHRASE words and repeat nothing: MaxArgs 4 and 3.)</summary>
    public bool RepeatsAnArgument => MaxArgs == int.MaxValue;

    /// <summary>The data category of the function result (§2023:15.2 → §2023:8.4.2) — what MOVE/comparison/DISPLAY consult.
    /// <para>
    /// ⚠ For a row whose <see cref="Result"/> rule is not <see cref="IntrinsicResultRule.Fixed"/> this is the
    /// DECLARED type's category, which is only the answer for a call whose arguments select that row of the
    /// §15.x.1 table. The binder resolves the call's actual type through
    /// <c>IntrinsicResultType.Resolve</c> and stores the resulting category on the bound node — read
    /// <c>BoundIntrinsicCall.ResultCategory</c>, not this, when a call is in hand.
    /// </para></summary>
    public PicCategory ResultCategory => CategoryOf(Type);

    /// <summary>THE §2023:15.2-type → §2023:8.4.2-category mapping, in ONE place so the declared and the argument-resolved
    /// paths cannot disagree. A NATIONAL-type function's result IS category national (§2023:15.2 type 4 — NATIONAL-OF
    /// §2023:15.66.1: "the type of the function is national"), and a BOOLEAN-type function's result IS class/category
    /// boolean with implicit usage bit (§2023:15.2 GR2; §2023:8.5.2.5 GR4 lists "a boolean function"), so the
    /// §2023:14.9.25.3 Table-16 legality and the string channels see the correct class — never an alphanumeric or
    /// numeric fold.
    /// <para>
    /// ⚠ INTEGER, NUMERIC and INDEX all fold to <see cref="PicCategory.Numeric"/> here. That is correct for every
    /// consumer that exists today — the distinctions are §2023:15.2 TYPE distinctions with no category of their own in
    /// §2023:8.4.2 — and it is exactly why <c>IntrinsicResultType.Resolve</c> returns an
    /// <see cref="IntrinsicType"/> rather than a category: the standard's classification survives the fold.
    /// </para></summary>
    public static PicCategory CategoryOf(IntrinsicType type) => type switch
    {
        IntrinsicType.National => PicCategory.National,
        IntrinsicType.Alphanumeric => PicCategory.Alphanumeric,
        IntrinsicType.Boolean => PicCategory.Boolean,
        _ => PicCategory.Numeric,
    };

    /// <summary>⛔ THE USAGE ISO §2023:15.2 GIVES A FUNCTION'S RESULT, in ONE place, asked by the category
    /// that <see cref="CategoryOf"/> folds the §2023:15.2 type to. §2023:15.2 GR1 "Alphanumeric functions have an implicit usage
    /// display", 2) "Boolean functions have an implicit usage bit" and 3) "National functions have an implicit usage
    /// national"; 4) numeric, 5) integer and 6) index functions state NO usage (only an operational sign and the shape
    /// of the value), so they answer <see langword="null"/> — a rule worded "described implicitly or explicitly as
    /// usage display or national" (STRING §2023:14.9.43.3 SR1, INSPECT §2023:14.9.22.3 SR2) therefore does not admit them.</summary>
    public static Usage? ImplicitUsageOf(PicCategory resultCategory) => resultCategory switch
    {
        PicCategory.Alphanumeric => Usage.Display,
        PicCategory.National => Usage.National,
        PicCategory.Boolean => Usage.Bit,
        _ => null,
    };
}
