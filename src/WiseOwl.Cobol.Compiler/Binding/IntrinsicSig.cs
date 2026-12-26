// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The ISO §2023:15.2 function-type classification — THE return-type column of the catalog (deep-dive D1):
/// Integer → scale-0 native integer; Numeric → exact NumX (unscaled long + scale) or double for the §2023:15.4.1
/// floating-math family; Alphanumeric/National → string; Boolean → bool; Index → occurrence number.</summary>
public enum IntrinsicType { Alphanumeric, Boolean, National, Numeric, Integer, Index }

/// <summary>The §2023:15.3 arity model: a fixed argument count, optional trailing arguments (e.g. the RANDOM seed,
/// NUMVAL-C's currency), or a variable-length list (the statistical functions).</summary>
public enum IntrinsicArity { Fixed, OptionalTrailing, Variadic }

/// <summary>The rational VALUE domain a §15.x.3 "The value of argument-1 shall be …" rule states for a §2023:15.4.1
/// binary64-family row. §2023:15.3 AR14
/// makes a value outside it EC-ARGUMENT-FUNCTION, and the renderer screens it on the EXACT operand before the
/// binary64 conversion (<c>CobolIntrinsics.DomainScaled</c> / <c>DomainDec</c> / <c>DomainReal</c>), because a
/// correctly-rounded conversion moves a value across the bound. <c>IntrinsicArgumentDomainDriftTests</c> derives
/// the column from the standard's own rule text, so a new row with such a rule cannot omit it.</summary>
public enum IntrinsicDomain { None, ClosedUnit, NonNegative, Positive, AboveMinusOne }

/// <summary>⛔ THE DESCRIPTION OF A NUMERIC FUNCTION'S RETURNED-VALUE ITEM, as DISPLAY shows it under
/// <c>--numeric-display decimal</c> (ISO §2023:15.4 puts the returned value in "a temporary elementary data
/// item" and §2023:15.4.1 leaves its characteristics to the implementor, so CLAUDE.md rule 1's precedence adopts the description
/// GnuCOBOL 3.2.0 gives each function's temporary; docs/CONFORMANCE.md DOC-A.1-92). One column, so the next function is
/// automatic: <see cref="Value"/> is right for every function whose temporary GnuCOBOL derives from the value alone
/// (<c>CobolNum.DeviceFunctionText</c>), and a function that is anything else says so on its row.
/// <c>FunctionDeviceFormDriftTests</c> pins the set of rows that say so.</summary>
public enum FunctionDeviceForm
{
    /// <summary>The temporary is described by the returned value alone (<c>cob_alloc_field</c>): ordinary integer and
    /// numeric functions, the default.</summary>
    Value,
    /// <summary>The returned value IS the content of an argument (§2023:15.7.1 ABS, §2023:15.59.4 RV1 MAX, §2023:15.63.4 RV1 MIN,
    /// §2023:15.61 MEDIAN, §2023:15.60 MEAN of one argument), so the temporary is a copy of that argument's item
    /// (<c>FunctionValueField</c>); a MEAN of several arguments is a computed value (<see cref="Value"/>).</summary>
    Argument,
    /// <summary>The temporary is an UNSIGNED DISPLAY item of exactly <see cref="IntrinsicSig.DeviceDigits"/> digit
    /// positions (DATE-OF-INTEGER, DAY-OF-INTEGER).</summary>
    FixedDigits,
    /// <summary>The call FOLDS at bind time into a numeric literal (LENGTH, BYTE-LENGTH of a fixed item - the two folds
    /// GnuCOBOL makes too), which DISPLAY shows as written; an unfolded call (a run-time length) is <see cref="Value"/>.</summary>
    Literal,
}

/// <summary>How a catalog row binds: <see cref="Runtime"/> — a runtime body; <see cref="Fold"/> — a
/// compile-time fold; <see cref="Deferred"/> — the renderer's never-hit backstop (P11 drove the backlog to
/// zero and it stays only so an unregistered row fails LOUD).
/// <para>⚠ There is no <c>Unsupported</c> member: every A.4.9 element is implemented (owner decision Q1;
/// DESIGN-locale-facility §12 T1–T7), so the locale rows bind <see cref="Runtime"/>, and an
/// enum case with zero rows is a lookup nobody reads (feedback_a_dead_lookup_is_also_unverified).</para></summary>
public enum IntrinsicBind { Runtime, Fold, Deferred }

/// <summary>The number of character positions an alphanumeric or national function's returned value has, where its definition
/// fixes it at compile time: "The number of character positions in this data item is specified in the function
/// definition" (§1989:A.2.3 GR1 for the 1989 module's alphanumeric functions). <see cref="Positions"/> is a constant count (CHAR's
/// one, CURRENT-DATE's 21), <see cref="OfArgument1"/> the length of argument-1 (LOWER-CASE, UPPER-CASE, REVERSE: "the same length
/// as argument-1"); the default is neither, a length only the run time knows or one this table does not state, which every static
/// size reader (<c>IntrinsicBinder.KnownWidth</c>) answers as unknown.</summary>
public readonly record struct IntrinsicResultLength(int? Positions, bool OfArgument1)
{
    /// <summary>The most character positions a returned value of run-time length can have, where the definition says so as a number (the 31 of
    /// EXCEPTION-STATUS). EXCEPTION-STATEMENT's 31 is that of the editions whose FLAG-85 asks it, 2002 and 2014 (§2014:15.29.2 RV2); 2023 has 63.</summary>
    public int? AtMost { get; private init; }

    /// <summary>The arguments a returned value of run-time length is never longer than.</summary>
    public IntrinsicLengthBound LongestOf { get; private init; }

    /// <summary>Whether the returned value can have no character positions although no argument is a zero-length item: TRIM of spaces
    /// (§2014:15.89.3 RV4).</summary>
    public bool CanBeEmpty { get; private init; }

    /// <summary>A returned value of exactly <paramref name="positions"/> character positions.</summary>
    public static IntrinsicResultLength Fixed(int positions) => new(positions, false);

    /// <summary>A returned value as long as argument-1.</summary>
    public static IntrinsicResultLength SameAsArgument1 => new(null, true) { LongestOf = IntrinsicLengthBound.Argument1 };

    /// <summary>A returned value of at most <paramref name="positions"/> character positions, whose own count an edition or the run time fixes.</summary>
    public static IntrinsicResultLength UpTo(int positions) => new(null, false) { AtMost = positions };

    /// <summary>A returned value of run-time length made of argument-1's characters, or of one character for each of them.</summary>
    public static IntrinsicResultLength UpToArgument1 => new(null, false) { LongestOf = IntrinsicLengthBound.Argument1 };

    /// <summary>TRIM's: argument-1 without the characters it removes, which can be all of them.</summary>
    public static IntrinsicResultLength PartOfArgument1 => UpToArgument1 with { CanBeEmpty = true };

    /// <summary>MAX's and MIN's: the content of one of the arguments.</summary>
    public static IntrinsicResultLength OfOneArgument => new(null, false) { LongestOf = IntrinsicLengthBound.EveryArgument };
}

/// <summary>Which arguments bound the length of a returned value (<see cref="IntrinsicResultLength.LongestOf"/>).</summary>
public enum IntrinsicLengthBound
{
    /// <summary>None: the definition bounds it by no argument.</summary>
    None,

    /// <summary>Argument-1.</summary>
    Argument1,

    /// <summary>The longest of the arguments.</summary>
    EveryArgument,
}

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

/// <summary>⛔ WHAT FIXES A FUNCTION'S RETURNED VALUE: the type 6 classifier reads two references of a function as ONE
/// term only when its arguments fix its value (<c>IntrinsicArgumentRules.SameTerm</c>), so <c>FUNCTION SQRT (N) - FUNCTION SQRT (N)</c>
/// cancels and <c>FUNCTION RANDOM - FUNCTION RANDOM</c> does not. Every catalogued function is held to a reviewed source by
/// <c>IntrinsicValueSourceDriftTests</c>, so a function added later states it.</summary>
public enum IntrinsicValueSource
{
    /// <summary>The arguments fix the value: two references over the same arguments return the same value.</summary>
    Arguments,

    /// <summary>The arguments fix the value only when argument-3 is written: an omitted argument-3 is the current year
    /// (§2023:15.100.3 AR5; DATE-TO-YYYYMMDD and DAY-TO-YYYYDDD by reference to it).</summary>
    ArgumentsOrCurrentYear,

    /// <summary>The run unit's state fixes the value, which can differ between two references in one statement: RANDOM's sequence,
    /// the clock, the time of compilation and the last exception raised.</summary>
    RunUnitState,
}
