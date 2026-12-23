// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Editions;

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
/// One catalog row (deep-dive D2 — the SINGLE source of result-category truth). The row carries NO argument-class column:
/// a function's §15.x.3 argument rules, position by position, are its ONE schema
/// (<c>IntrinsicArgumentRules.Verified</c>, an <c>ArgClass</c> per position), which the class screen, the binder's bespoke
/// arms (the MAX/MIN polymorphism, the locale-name position) and the FLAG-NATIVE-ARITHMETIC pass all ask. The row's former
/// <c>ArgKinds</c> character string was a second, unaudited declaration of the same fact keyed by the same codes, and the
/// two disagreed (BYTE-LENGTH declared "s" where §2023:15.14.3 admits any class; FIND-STRING's "sssii" was its written
/// phrase words, not its arguments).
/// <paramref name="Float"/> marks the §2023:15.4.1 floating-math family (computes in double; the emitter quantizes via
/// the one <c>FromDouble</c>). <paramref name="DomainRule"/> is the COBOL-2023 rule of the row's <see cref="IntrinsicDomain"/>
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
    IntrinsicBind Bind, bool Float,
    IntrinsicResultRule Result = IntrinsicResultRule.Fixed,
    IntrinsicDomain Domain = IntrinsicDomain.None, string? DomainRule = null, int? DomainRule1989 = null,
    FunctionDeviceForm DeviceForm = FunctionDeviceForm.Value, int DeviceDigits = 0,
    IntrinsicResultLength Length = default,
    IntrinsicValueSource ValueSource = IntrinsicValueSource.Arguments,
    string? ArgumentsIntroducedBy = null)
{
    /// <summary>The function the row is of, set where the catalog takes the row.</summary>
    public IntrinsicFunction Id { get; init; }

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

/// <summary>
/// The ONE declarative intrinsic-function table (ISO §2023:15.6 summary of functions; deep-dive D2 — replaces the
/// legacy's ad-hoc AlphanumericFunctions set + scattered special cases). Adding a function is one row. Every
/// catalogued ISO function is LIVE (P11 drove the <see cref="IntrinsicBind.Deferred"/> backlog to zero): each row
/// binds <see cref="IntrinsicBind.Runtime"/> (a runtime body) or <see cref="IntrinsicBind.Fold"/> (a compile-time
/// fold — LENGTH/BYTE-LENGTH/the ALGEBRAIC family/WHEN-COMPILED); the A.4.9 locale rows bind Runtime (there is no
/// Unsupported member — the module is claimed). The
/// <see cref="IntrinsicBind.Deferred"/> member remains only as the renderer's never-hit backstop. Edition windows for post-85 rows beyond the 2023 seven-function
/// delta (docs/VERSION_CHANGE_REFERENCE.md rows 65–73) are firmed against the 2002/2014/2023 standards per the
/// docs/rearchitecture/PHASE-11 §7 window-authority table.
/// </summary>
public static class IntrinsicCatalog
{
    /// <summary>The function a written name denotes. An intrinsic-function-name is a word the standard defines (§2023:8.11), not
    /// a user-defined word, so it matches on the BASIC LETTERS ALONE (ISO §2023:8.1.3.2 3) a), 4)): <c>İNTEGER</c>
    /// (U+0130) is no INTEGER, and it is no user-defined word that folds to INTEGER either: the Annex C fold applies no pair
    /// from an extended letter to a basic one (kb/Work PB4420), so a USER-DEFINED word asks this same question.</summary>
    public static bool TryGet(string name, out IntrinsicSig sig)
    {
        var function = IntrinsicFunctionNames.Named(name);
        sig = function is { } known ? Table[known] : default;
        return function is not null;
    }

    /// <summary>The row of <paramref name="function"/>.</summary>
    public static IntrinsicSig Of(IntrinsicFunction function) => Table[function];

    /// <summary>⛔ THE PARAGRAPH OF THE 1989 INTRINSIC FUNCTION MODULE THAT DEFINES A FUNCTION (kb/Work PB4950): ANSI X3.23a-1989
    /// Section A prints one paragraph per function, <c>2.5 THE ACOS FUNCTION</c> through <c>2.46 THE WHEN-COMPILED FUNCTION</c>, in
    /// ALPHABETICAL order, after 2.1 to 2.4 (the module's introduction, ARGUMENTS, TYPES OF FUNCTIONS and the summary table). The
    /// module's functions are the rows introduced at COBOL-85, so the number is derived from the table, never listed:
    /// the n-th by ordinal name is paragraph 5 + n, and <c>Intrinsic1989ModuleDriftTests</c> reads every heading of the standard
    /// against it. Null for a function the 1989 module does not define (every one a later edition introduced).</summary>
    public static int? Paragraph1989(IntrinsicFunction function) => Numbering.Module1989.TryGetValue(function, out int n) ? n : null;

    /// <summary>⛔ THE CLAUSE OF ISO/IEC 1989:2002, 1989:2014 OR 1989:2023 THAT DEFINES A FUNCTION, <c>15.n</c> (PB4950's "cite the
    /// rule of the edition the program was compiled under"): each edition's §15 prints one clause per function in ALPHABETICAL order after its
    /// introduction (2002: 15.1 to 15.5, so ABS is 15.6; 2014 and 2023: 15.1 to 15.6, so ABS is 15.7), so the number is the function's place by
    /// ordinal name among the functions the edition has, never listed: <c>IntrinsicEditionClausesDriftTests</c> reads every heading of the three
    /// editions against it. Null for a function the edition lacks (introduced later, or removed before it) and for any other edition.</summary>
    public static int? Paragraph(int editionYear, IntrinsicFunction function) =>
        Numbering.ClausesOf(editionYear) is { } clauses && clauses.ByFunction.TryGetValue(function, out int n) ? n : null;

    /// <summary>The function <paramref name="editionYear"/>'s clause <c>15.</c><paramref name="clause"/> defines (<see cref="Paragraph"/> read the
    /// other way), or null when that clause defines none.</summary>
    public static IntrinsicFunction? FunctionAt(int editionYear, int clause) =>
        Numbering.ClausesOf(editionYear) is { } clauses && clauses.ByClause.TryGetValue(clause, out var function) ? function : null;

    /// <summary>The catalog: a row for every function, which states what the function is and never its name or its edition window
    /// (<see cref="IntrinsicFunctionNames"/> has those).</summary>
    private static readonly FunctionTable<IntrinsicSig> Table = new(function => Build(function) with
    {
        Id = function,
        Window = IntrinsicFunctionNames.WindowOf(function),
    });

    /// <summary>Every function's row.</summary>
    public static IEnumerable<IntrinsicSig> All => FunctionTable<IntrinsicSig>.Functions.Select(Of);

    /// <summary><see cref="IntrinsicSig.MaxArgs"/> of a function whose argument repeats without limit.</summary>
    private const int Unbounded = int.MaxValue;

    /// <summary>⛔ THE CITATION NUMBERING, BUILT ON FIRST USE AND PER EDITION: only a diagnostic's citation paragraph reads these maps, and only
    /// for the one edition it cites, so a compile that cites none builds none, and one that cites builds that edition's map alone.</summary>
    private static class Numbering
    {
        public static readonly FrozenDictionary<IntrinsicFunction, int> Module1989 =
            InAlphabeticalOrder(s => s.IntroducedIn == 85).ToFrozenDictionary(p => p.Function, p => 5 + p.Place);

        // The first function clause of each edition whose numbers Paragraph derives: the clauses before the first function (15.1 General
        // format of functions and the like) differ by edition. One lazy map per edition, so an edition not asked for is never built.
        private static readonly Lazy<(FrozenDictionary<IntrinsicFunction, int> ByFunction, FrozenDictionary<int, IntrinsicFunction> ByClause)> Of2002 = new(() => Build(2002, 6));
        private static readonly Lazy<(FrozenDictionary<IntrinsicFunction, int> ByFunction, FrozenDictionary<int, IntrinsicFunction> ByClause)> Of2014 = new(() => Build(2014, 7));
        private static readonly Lazy<(FrozenDictionary<IntrinsicFunction, int> ByFunction, FrozenDictionary<int, IntrinsicFunction> ByClause)> Of2023 = new(() => Build(2023, 7));

        /// <summary>The clause maps of <paramref name="editionYear"/>, or null for an edition whose §15 this does not number.</summary>
        public static (FrozenDictionary<IntrinsicFunction, int> ByFunction, FrozenDictionary<int, IntrinsicFunction> ByClause)? ClausesOf(int editionYear) => editionYear switch
        {
            2002 => Of2002.Value,
            2014 => Of2014.Value,
            2023 => Of2023.Value,
            _ => null,
        };

        private static (FrozenDictionary<IntrinsicFunction, int> ByFunction, FrozenDictionary<int, IntrinsicFunction> ByClause) Build(int editionYear, int firstFunctionClause)
        {
            var inOrder = InAlphabeticalOrder(s => s.Window.IsInForceAt(editionYear)).ToArray();
            return (inOrder.ToFrozenDictionary(p => p.Function, p => firstFunctionClause + p.Place),
                inOrder.ToFrozenDictionary(p => firstFunctionClause + p.Place, p => p.Function));
        }

        /// <summary>The functions <paramref name="has"/> admits, each with its place among them by ordinal name.</summary>
        private static IEnumerable<(IntrinsicFunction Function, int Place)> InAlphabeticalOrder(Func<IntrinsicSig, bool> has) =>
            All.Where(has).OrderBy(s => s.Name, StringComparer.Ordinal).Select((s, place) => (s.Id, place));
    }

#pragma warning disable CS8524 // a FunctionTable's row function: every member has an arm, and no other value reaches it
    private static IntrinsicSig Build(IntrinsicFunction function) => function switch
    {
        // ── The 1989 Intrinsic Function Module (IntroducedIn 85 — the NIST IF101A..IF142A surface) ──────────
        // §2023:15.4.1 floating-math family (double + FromDouble quantization; Float: true).
        IntrinsicFunction.Acos => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true, Domain: IntrinsicDomain.ClosedUnit, DomainRule: "§2023:15.8.3 rule 2", DomainRule1989: 2),    // §2023:15.8
        IntrinsicFunction.Asin => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true, Domain: IntrinsicDomain.ClosedUnit, DomainRule: "§2023:15.10.3 rule 2", DomainRule1989: 2),  // §2023:15.10
        IntrinsicFunction.Atan => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true),           // §2023:15.11
        IntrinsicFunction.Cos => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true),             // §2023:15.20
        IntrinsicFunction.Sin => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true),             // §2023:15.82
        IntrinsicFunction.Tan => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true),             // §2023:15.89
        IntrinsicFunction.Sqrt => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true, Domain: IntrinsicDomain.NonNegative, DomainRule: "§2023:15.84.3 rule 2", DomainRule1989: 2),           // §2023:15.84
        IntrinsicFunction.Log => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true, Domain: IntrinsicDomain.Positive, DomainRule: "§2023:15.55.3 rule 2", DomainRule1989: 2),             // §2023:15.55
        IntrinsicFunction.Log10 => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true, Domain: IntrinsicDomain.Positive, DomainRule: "§2023:15.56.3 rule 2", DomainRule1989: 2),         // §2023:15.56
        IntrinsicFunction.Annuity => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, true, Domain: IntrinsicDomain.NonNegative, DomainRule: "§2023:15.9.3 rule 2", DomainRule1989: 2),    // §2023:15.9
        IntrinsicFunction.PresentValue => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 2, Unbounded, IntrinsicBind.Runtime, true, Domain: IntrinsicDomain.AboveMinusOne, DomainRule: "§2023:15.74.3 rule 2", DomainRule1989: 2), // §2023:15.74
        IntrinsicFunction.Random => new(IntrinsicType.Numeric, IntrinsicArity.OptionalTrailing, 0, 1, IntrinsicBind.Runtime, true, ValueSource: IntrinsicValueSource.RunUnitState),      // §2023:15.75
        IntrinsicFunction.StandardDeviation => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, true), // §2023:15.86
        IntrinsicFunction.Variance => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, true),          // §2023:15.98

        // Exact numeric / integer family (unscaled Int128 at a known scale — deep-dive D1).
        IntrinsicFunction.Factorial => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false), // §2023:15.36
        IntrinsicFunction.Integer => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),       // §2023:15.44
        IntrinsicFunction.IntegerPart => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false), // §2023:15.49
        IntrinsicFunction.Mod => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, false),      // §2023:15.64
        IntrinsicFunction.Rem => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, false),      // §2023:15.77
        IntrinsicFunction.Max => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsUniformArguments, DeviceForm: FunctionDeviceForm.Argument, Length: IntrinsicResultLength.OfOneArgument),  // §2023:15.59.1
        IntrinsicFunction.Min => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsUniformArguments, DeviceForm: FunctionDeviceForm.Argument, Length: IntrinsicResultLength.OfOneArgument),  // §2023:15.63.1
        IntrinsicFunction.OrdMax => new(IntrinsicType.Integer, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false), // §2023:15.71
        IntrinsicFunction.OrdMin => new(IntrinsicType.Integer, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false), // §2023:15.72
        IntrinsicFunction.Sum => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.IntegerFollowsAllArguments),  // §2023:15.88.1
        IntrinsicFunction.Mean => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false, DeviceForm: FunctionDeviceForm.Argument), // §2023:15.60
        IntrinsicFunction.Median => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false, DeviceForm: FunctionDeviceForm.Argument), // §2023:15.61
        IntrinsicFunction.Midrange => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false), // §2023:15.62
        IntrinsicFunction.Range => new(IntrinsicType.Numeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.IntegerFollowsAllArguments), // §2023:15.76.1
        IntrinsicFunction.Numval => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),       // §2023:15.67
        IntrinsicFunction.NumvalC => new(IntrinsicType.Numeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime, false), // §2023:15.68

        // Character family + LENGTH/ORD.
        IntrinsicFunction.Char => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false, Length: IntrinsicResultLength.Fixed(1)),      // §2023:15.15
        IntrinsicFunction.Ord => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),             // §2023:15.70
        IntrinsicFunction.Length => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold, false, DeviceForm: FunctionDeviceForm.Literal),          // §2023:15.50 (D7 compile-time fold)
        IntrinsicFunction.LowerCase => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.SameAsArgument1), // §2023:15.57.1
        IntrinsicFunction.UpperCase => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.SameAsArgument1), // §2023:15.97.1
        IntrinsicFunction.Reverse => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.SameAsArgument1), // §2023:15.78.1

        // Date/time family (CobolDate; integer date form §2023:15.5.2).
        IntrinsicFunction.CurrentDate => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime, false, Length: IntrinsicResultLength.Fixed(21), ValueSource: IntrinsicValueSource.RunUnitState), // §2023:15.21
        IntrinsicFunction.WhenCompiled => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Fold, false, Length: IntrinsicResultLength.Fixed(21), ValueSource: IntrinsicValueSource.RunUnitState),  // §2023:15.99 (compile-time constant, r2)
        IntrinsicFunction.DateOfInteger => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false, DeviceForm: FunctionDeviceForm.FixedDigits, DeviceDigits: 8), // §2023:15.22
        IntrinsicFunction.DayOfInteger => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false, DeviceForm: FunctionDeviceForm.FixedDigits, DeviceDigits: 7),   // §2023:15.24
        IntrinsicFunction.IntegerOfDate => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false), // §2023:15.46
        IntrinsicFunction.IntegerOfDay => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),   // §2023:15.47

        // ── COBOL-2002 additions (every row binds Runtime or Fold; IntrinsicBindDriftTests holds it) ─────────
        // ABS is a 2002 function (ISO/IEC 1989:2002 Annex F.2 item 78 heads the new-function list with it), NOT a
        // 2014 one: the introduction of every row is IntrinsicFunctionNames', held to the committed per-edition introduction
        // lists by IntrinsicIntroductionDriftTests.
        IntrinsicFunction.Abs => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.IntegerFollowsArgument1, DeviceForm: FunctionDeviceForm.Argument),     // §2023:15.7.1
        IntrinsicFunction.E => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime, true),                 // §2023:15.27
        IntrinsicFunction.Pi => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime, true),               // §2023:15.73
        IntrinsicFunction.Exp => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true),            // §2023:15.34
        IntrinsicFunction.Exp10 => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, true),        // §2023:15.35
        IntrinsicFunction.Sign => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),       // §2023:15.81
        IntrinsicFunction.FractionPart => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false), // §2023:15.42
        // BOOLEAN-OF-INTEGER (§2023:15.13) — argument-1's binary value as a boolean item of argument-2 positions
        // (rightmost = low-order digit; zero-filled or TRUNCATED ON THE LEFT — the result is arg-1 mod
        // 2^arg-2, Annex D.10). A boolean function result IS class/category boolean (§2023:15.2 GR2).
        IntrinsicFunction.BooleanOfInteger => new(IntrinsicType.Boolean, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, false), // §2023:15.13
        // BYTE-LENGTH (§2023:15.14) — a COMPILE-TIME FOLD like LENGTH (§2023:15.50), but counting BYTES, not character
        // positions (the D7 distinction). The per-usage byte widths are IMPLEMENTOR-DEFINED (§2023:13.18.60.4 GR4/6/7/
        // 8/11/12; §2023:8.1.2) — WiseOwl COBOL pins them in DataItem.ByteWidth (documented in INTRINSICS_DESIGN):
        // 1 byte/character-position for DISPLAY (and boolean/BIT, the §2023:13.18.40.4 R14 one-character
        // representation), 2 bytes/position for NATIONAL (UTF-16, D-N1), the binary/packed StorageWidth,
        // 4/8 for the float trio, 8 for index/pointer/object-reference carriers. Runtime-length shapes
        // (ref-mod / ODO / ANY LENGTH) stay loud by name (§2023:15.14.4 RV2/r5, the LENGTH discipline).
        IntrinsicFunction.ByteLength => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold, false, DeviceForm: FunctionDeviceForm.Literal),   // §2023:15.14 (byte size ≠ FUNCTION LENGTH, D7); the runtime body serves the runtime-length shapes
        // CHAR-NATIONAL (§2023:15.16) — the national twin of CHAR: the character at the 1-based ordinal position of
        // the NATIONAL program collating sequence (native UTF-16 order; a non-native ALPHABET … FOR NATIONAL
        // sequence rides the CollateNat/__COLLATE_NAT channel, P10 Step 4). Result class national (§2023:15.16.1).
        IntrinsicFunction.CharNational => new(IntrinsicType.National, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),  // §2023:15.16
        // The Y2K windowing trio (§2023:15.23/§2023:15.25/§2023:15.100) — ONE windowing core (CobolDate.YearToYyyy); the
        // composite pair is defined BY REFERENCE to it (§2023:15.23.4 RV1 / §2023:15.25.4 RV1). The window is ALWAYS 100
        // years ending at maximum-year = argument-2 + argument-3 (argument-2 = a SIGNED offset, default 50 —
        // NOT a window size; argument-3 defaults to the year at EXECUTION time, §2023:15.100.3 AR5).
        IntrinsicFunction.DateToYyyymmdd => new(IntrinsicType.Integer, IntrinsicArity.OptionalTrailing, 1, 3, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.ArgumentsOrCurrentYear), // §2023:15.23
        IntrinsicFunction.DayToYyyyddd => new(IntrinsicType.Integer, IntrinsicArity.OptionalTrailing, 1, 3, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.ArgumentsOrCurrentYear),   // §2023:15.25
        IntrinsicFunction.YearToYyyy => new(IntrinsicType.Integer, IntrinsicArity.OptionalTrailing, 1, 3, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.ArgumentsOrCurrentYear),     // §2023:15.100
        // DISPLAY-OF (§2023:15.26) / NATIONAL-OF (§2023:15.66) — the sanctioned national↔alphanumeric repertoire pair
        // (P10 national wave). Argument-2 is a one-character SUBSTITUTION CHARACTER (§2023:15.26.3 AR2 / §2023:15.66.3 AR2 —
        // the 2023 text names no codeset facility), so both argument forms are fully implemented.
        IntrinsicFunction.DisplayOf => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime, false, Length: IntrinsicResultLength.UpToArgument1),   // §2023:15.26
        IntrinsicFunction.NationalOf => new(IntrinsicType.National, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime, false, Length: IntrinsicResultLength.UpToArgument1),     // §2023:15.66
        IntrinsicFunction.ExceptionFile => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 0, 1, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.RunUnitState, ArgumentsIntroducedBy: Constructs.ExceptionFileArgument2023), // §2023:15.28 (no-arg form r1; the 2023 file-connector-arg form renders loud — VCR row 68)
        // The EXCEPTION-* family renders the runtime last-exception register (EcFunctions, the §11 EC model).
        // The -N national twins — EXCEPTION-FILE-N §2023:15.29 / EXCEPTION-LOCATION-N §2023:15.31, the ONLY two ISO
        // defines (no -N exists for EXCEPTION-STATEMENT/-STATUS) — are the same renderings projected national
        // through the ONE NationalOf repertoire translator (P10 Step-11 EC-N wave); their National type rows
        // carry the category-national result. EXCEPTION-FILE-N's 2023 file-connector-argument form (§2023:15.29.4
        // r2, E.3.3 item 26) renders loud like the base's — VCR row 69, PHASE-13 Step 9.
        IntrinsicFunction.ExceptionFileN => new(IntrinsicType.National, IntrinsicArity.OptionalTrailing, 0, 1, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.RunUnitState, ArgumentsIntroducedBy: Constructs.ExceptionFileNArgument2023),   // §2023:15.29
        IntrinsicFunction.ExceptionLocation => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.RunUnitState),  // §2023:15.30
        IntrinsicFunction.ExceptionLocationN => new(IntrinsicType.National, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.RunUnitState),   // §2023:15.31
        IntrinsicFunction.ExceptionStatement => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.RunUnitState, Length: IntrinsicResultLength.UpTo(31)), // §2023:15.32
        IntrinsicFunction.ExceptionStatus => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.RunUnitState, Length: IntrinsicResultLength.UpTo(31)),    // §2023:15.33
        IntrinsicFunction.HighestAlgebraic => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold, false, Result: IntrinsicResultRule.IntegerFollowsArgument1), // §2023:15.43.1 (compile-time PICTURE fold)
        IntrinsicFunction.LowestAlgebraic => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold, false, Result: IntrinsicResultRule.IntegerFollowsArgument1),  // §2023:15.58.1 (compile-time PICTURE fold)
        IntrinsicFunction.IntegerOfBoolean => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false), // §2023:15.45 — the unsigned MSB-first value of the bit configuration (r1)
        // The A.4.9 locale module (optional, claimed: DESIGN-locale-facility): the four locale functions take a bare POSITIONAL
        // [locale-name-1], no LOCALE keyword (§2023:15.51.2 `FUNCTION LOCALE-COMPARE ( argument-1 argument-2 [ locale-name-1 ] )`,
        // and .52.2/.53.2/.54.2 alike). STANDARD-COMPARE (§2023:15.85) is A.4.9 item 11 but NOT locale-dependent: it consumes
        // an ISO/IEC 14651:2020 cultural ordering table (SPECIAL-NAMES ORDER TABLE, §2023:12.3.7.4 GR17), and its support is
        // claimed under A.3 item 25 over the derived CLDR/UCA collation engine, so its row binds Runtime.
        // ⛔ LOCALE-DATE AND LOCALE-TIME BOTH TAKE ARGUMENT-1 AS ALPHANUMERIC OR NATIONAL, NEVER AN INTEGER.
        // §2023:15.52.3 AR1 and §2023:15.53.3 AR1 each say "Argument-1 shall be of class ALPHANUMERIC OR
        // NATIONAL and shall be 8 [resp. 6] CHARACTER POSITIONS in length", and the normative Table 21 agrees
        // for both: `Anum1 or Nat1, Loc2`; the two rows carry the same value.
        // ⚠ ANNEX D DISAGREES AND DOES NOT GOVERN: D.31.4.2 describes argument-1 as "a date in standard date
        // form (YYYYMMDD)", which reads as an integer — but Annex D is marked `(informative)` and §1167 calls it
        // an explanation of features, so clause 15 and Table 21 decide. A concepts annex is not a rule.
        // DESIGN-locale-facility §4.7/§4.8: the trailing position is §2023:15.3 argument type 8 (AR8), a
        // LOCALE-NAME — a word resolved in the SPECIAL-NAMES locale table by IntrinsicBinder.BindLocaleFunction, never an
        // operand (ArgClass.LocaleName in the function's argument schema). The runtime methods are CobolLocale.*.
        IntrinsicFunction.LocaleCompare => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 2, 3, IntrinsicBind.Runtime, false), // §2023:15.51 (A.4.9 item 2) — Table 21 `Alph1/Anum1/Nat1, Alph2/Anum2/Nat2, Loc3`
        IntrinsicFunction.LocaleDate => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime, false),     // §2023:15.52 (A.4.9 item 3) — §2023:15.52.3 AR1: alphanumeric/national, 8 character positions
        IntrinsicFunction.LocaleTime => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime, false),     // §2023:15.53 (A.4.9 item 4) — §2023:15.53.3 AR1: alphanumeric/national, 6 character positions
        // ⛔ 2014, not 2002 (kb/Work R28): the WG4 CD 1.2 (2009) Annex D.2 item 4 lists
        // BOTH among "the intrinsic functions ... introduced in this committee draft International Standard"
        // (the draft of ISO 1989:2014). A 2002 window would over-accept at --std 2002.
        IntrinsicFunction.LocaleTimeFromSeconds => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime, false), // §2023:15.54 (A.4.9 item 5)
        IntrinsicFunction.SecondsPastMidnight => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 0, 0, IntrinsicBind.Runtime, false, ValueSource: IntrinsicValueSource.RunUnitState), // §2023:15.80 — NUMERIC (fractional seconds); the RunUnit.Clock seam, scale 7
        // STANDARD-COMPARE (§2023:15.85.2: `FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ]
        // [ argument-4 ] )`) binds through IntrinsicBinder.BindStandardCompare onto CobolIntrinsics.StandardCompare.
        // ⛔ THE ARGUMENT SCHEMA IS READ FROM THE FORMAT (IntrinsicArgumentRules.Verified): position 3 is the ORDERING-NAME
        // (§2023:15.3 argument type 12 (AR12), a NAME, never an operand — ArgClass.OrderingName) and position 4 the integer
        // ordering level (§2023:15.85.3 AR6). The bespoke binder consumes the word, so it never reaches an operand list,
        // and IntrinsicArgumentRules.NonOperandArgumentKinds carries its disposition. IntroducedIn 2002: ORDER and its clause are 2002 reservations
        // (reserved-words.json ORDER r85 false / r2002 true), and Annex E lists no STANDARD-COMPARE delta;
        // VERSION_CHANGE_REFERENCE records the derivation and its limits.
        IntrinsicFunction.StandardCompare => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 2, 4, IntrinsicBind.Runtime, false), // §2023:15.85 (A.4.9 item 11 + A.3 item 25 — support claimed)
        // The TEST validators (§2023:15.90/§2023:15.91/§2023:15.93/§2023:15.94) — verdict chains beside their value parsers:
        // the date pair is year-before-month-before-day (D.31.3.8/9 confirm codes 0/1/2[/3]); the NUMVAL
        // pair is 0 / first-error position (the "0 1"→3 embedded-space sub-note; arithmetic-mode digit caps)
        // / LENGTH+1 (the r1c leg — zero-length, all-spaces, incomplete like " +."). TEST-NUMVAL-C rides the
        // ONE BindNumvalCFamily bespoke bind (currency injection + ANYCASE, §2023:15.94.3 AR1 → §2023:15.68.3).
        IntrinsicFunction.TestDateYyyymmdd => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false), // §2023:15.90
        IntrinsicFunction.TestDayYyyyddd => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),   // §2023:15.91
        IntrinsicFunction.TestNumval => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),        // §2023:15.93
        IntrinsicFunction.TestNumvalC => new(IntrinsicType.Integer, IntrinsicArity.OptionalTrailing, 1, 2, IntrinsicBind.Runtime, false), // §2023:15.94
        // NOTE — CONCATENATE is NOT an ISO/IEC 1989 function and is intentionally ABSENT from this catalog.
        // The P11 anchor re-scout established (docs/rearchitecture/PHASE-11-scout-notes.md, spec:concat-smallest)
        // that the string "CONCATENATE" has ZERO occurrences anywhere in ISO/IEC 1989:2023 — not in §15, not in
        // the §2023:8.9 intrinsic-function-name list, not in the Annex E incompatibility/substitution lists, not in
        // the archaic/obsolete lists. §2023:15.18 CONCAT is a NEW-IN-2023 function (Annex E.3 item 23 "has been
        // added"); there is no evidence CONCATENATE was ever an ISO name at any edition. The earlier catalog row
        // (window [2002,2023), premised on "CONCATENATE = the 2002/2014 name removed in 2023") was audit drift —
        // a 2023 removal of a real 2002 function would appear in the E.2 incompatibility list, and it does not.
        // CONCATENATE is a vendor extension (Micro Focus / GnuCOBOL / ACUCOBOL); a reference to it correctly
        // draws COBOL1501 ("not an intrinsic function of ISO/IEC 1989"). Adding it as a dialect-gated vendor
        // extension is a SEPARATE decision for a future vendor-extension wave, not an ISO edition window.

        // ── COBOL-2014 additions — windows CONFIRMED (kb/Work R28): the WG4 CD 1.2 (2009) Annex
        // D.2 item 4 new-function list, adversarially verified against the published-2014 inventory. The
        // windows are not provisional; NUMVAL-F/TEST-NUMVAL-F are not in this block but 2002 (the COBOL Consortium's COBOL 2002
        // introduction names them as 2002 additions), and LOCALE-TIME-FROM-SECONDS/SECONDS-PAST-MIDNIGHT are 2014 here. ──────────────────────────
        IntrinsicFunction.CombinedDatetime => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, false), // §2023:15.17
        // ⚠ The FORMATTED-* family's result type follows argument-1 — the FORMAT literal (§2023:15.38.1/§2023:15.39.1/
        // §2023:15.40.1/§2023:15.41.1) — so FUNCTION FORMATTED-DATE(N"YYYYMMDD" D) is a NATIONAL function even though the
        // date it renders is an integer. §2023:15.38.3 AR1 and siblings admit "a national or alphanumeric literal".
        IntrinsicFunction.FormattedCurrentDate => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1, ValueSource: IntrinsicValueSource.RunUnitState, Length: IntrinsicResultLength.UpToArgument1), // §2023:15.38.1
        IntrinsicFunction.FormattedDate => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.UpToArgument1),        // §2023:15.39.1
        IntrinsicFunction.FormattedDatetime => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 3, 4, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.UpToArgument1), // §2023:15.40.1 (a4 = optional offset minutes)
        IntrinsicFunction.FormattedTime => new(IntrinsicType.Alphanumeric, IntrinsicArity.OptionalTrailing, 2, 3, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.UpToArgument1),      // §2023:15.41.1 (a3 = optional offset minutes)
        IntrinsicFunction.IntegerOfFormattedDate => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, false), // §2023:15.48
        // ⛔ 2002, not 2014 (kb/Work R28): the COBOL Consortium's COBOL 2002 introduction
        // names NUMVAL-F/TEST-NUMVAL-F among the functions ADDED by COBOL 2002, and both are ABSENT from the
        // WG4 2014-cycle drafts' new-function lists. A 2014 window would reject legal 2002 COBOL.
        IntrinsicFunction.NumvalF => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),        // §2023:15.69
        IntrinsicFunction.SecondsFromFormattedTime => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, false), // §2023:15.79
        IntrinsicFunction.TestFormattedDatetime => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 2, 2, IntrinsicBind.Runtime, false), // §2023:15.92
        IntrinsicFunction.TestNumvalF => new(IntrinsicType.Integer, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false),   // §2023:15.95 — 2002 per the R28 research (see NUMVAL-F above)
        IntrinsicFunction.Trim => new(IntrinsicType.Alphanumeric, IntrinsicArity.Variadic, 1, Unbounded, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1, Length: IntrinsicResultLength.PartOfArgument1), // §2023:15.96.1 — arg-1 + the LEADING/TRAILING phrase + one-or-more argument-2 trim chars (special bind path)

        // ── COBOL-2023 additions (docs/VERSION_CHANGE_REFERENCE.md rows 65–73) ────────────────────────────────
        IntrinsicFunction.Baseconvert => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 3, 3, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1), // §2023:15.12.1
        IntrinsicFunction.Concat => new(IntrinsicType.Alphanumeric, IntrinsicArity.Variadic, 2, Unbounded, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsConcatArguments), // §2023:15.18.1
        IntrinsicFunction.Convert => new(IntrinsicType.Alphanumeric, IntrinsicArity.Variadic, 3, 4, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsDestinationFormat), // §2023:15.19.1/.2 — arg-1 source-format destination-format = 3 arguments minimum, 4 with the trailing HEX (bespoke positional bind; the destination keywords, not an argument, decide the type)
        IntrinsicFunction.FindString => new(IntrinsicType.Integer, IntrinsicArity.Variadic, 2, 3, IntrinsicBind.Runtime, false), // §2023:15.37 — arg-1 arg-2 [LAST] [[START AFTER] arg-3] [ANYCASE] (special bind path)
        IntrinsicFunction.ModuleName => new(IntrinsicType.Alphanumeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Runtime, false), // §2023:15.65 — the ACTIVATING/CURRENT/NESTED/STACK/TOP-LEVEL keyword (special bind path)
        IntrinsicFunction.SmallestAlgebraic => new(IntrinsicType.Numeric, IntrinsicArity.Fixed, 1, 1, IntrinsicBind.Fold, false, Result: IntrinsicResultRule.IntegerFollowsArgument1), // §2023:15.83.1 (compile-time PICTURE fold)
        IntrinsicFunction.Substitute => new(IntrinsicType.Alphanumeric, IntrinsicArity.Variadic, 3, Unbounded, IntrinsicBind.Runtime, false, Result: IntrinsicResultRule.FollowsArgument1), // §2023:15.87.1 — arg-1 + one-or-more [ANYCASE][FIRST|LAST] arg-2 arg-3 pairs (special bind path)
    };
#pragma warning restore CS8524
}
