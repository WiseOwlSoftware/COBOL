// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The shared spine the decomposed backend emitters/renderers cooperate over (DESIGN §17 §2.1): the
/// output <see cref="Writer"/> and the bound DATA DIVISION model (<see cref="Data"/>), plus the derived
/// SPECIAL-NAMES render config. IMMUTABLE since P7 Step 3 (renamed from <c>EmissionContext</c>, ending the
/// legacy-tree name collision): the four mutable receiver fields (<c>TargetScale</c>/<c>TargetReal</c>/
/// <c>TargetRounding</c>/<c>InSizeErrorContext</c>) and their manual set/reset discipline are DELETED — the
/// receiver a numeric render is computed for now travels BY PARAMETER (<see cref="ReceiverContext"/>), killing
/// the H1 staleness class by construction.
/// </summary>
internal sealed class EmitContext(CodeWriter writer, DataBindResult data, NameAllocator names, GroupAtomTable atoms,
    Lazy<string> whenCompiledStamp, RangeCollationFields rangeCollations, ElementEmissionScope unitElement, TreeEmission? tree = null, string? unitType = null)
{
    /// <summary>The name of the type the unit's static members (its numeric profiles) belong to: the program class a <see cref="Tree"/> stands in, the class or interface an OO unit emits into,
    /// or a host entry's class, whose data <c>ProgramEmitter</c> emits with the entry class as its unit (kb/Work PB6882, the profile a seed names); null only where no unit is open,
    /// and a seed that names a profile there is refused.</summary>
    public string? UnitType { get; } = tree?.SelfType ?? unitType;

    /// <summary>The unit's emit-tree builder and place builder (<see cref="TreeEmission"/>), or null for a unit that stands in no program class: a converted
    /// family writes its nodes through it and keeps its text where it is null.</summary>
    public TreeEmission? Tree { get; } = tree;

    /// <summary>The unit's emit tree, for a member that builds only as nodes: every program class and OO class half lowers one, so its absence is a defect <paramref name="who"/>
    /// reports by name.</summary>
    public TreeEmission RequiredTree(string who) => Tree ?? throw new InvalidOperationException($"{who}: the unit has no emit tree (every program class and OO class half has one)");

    /// <summary>⛔ THE CLASS WHOSE MEMBERS THE USE MACHINERY IS (the exception selectors <c>__EcDispatch</c>, <c>__EcPerform</c>, <c>__RunF3</c> and <c>__EcObjDispatch</c>, the input-output
    /// checks <c>__IoCheck</c> and <c>__IoCheckEc</c>, a report's USE BEFORE REPORTING selector): the unit's class, or null in an object-oriented method, where they are local functions of
    /// the method (<c>DispatchEmitter.UseMachinery</c>). The one answer every caller of them reads: a method lowers into its class's tree, so the tree alone does not say where they stand.</summary>
    public ModuleType? UseMachineryOwner => Element.Kind == EmittedElementKind.Method ? null : Tree?.Self;

    private EmitBuilder? _ownBuilder;

    /// <summary>⛔ THE BUILDER THE CODE NOW EMITTED WRITES NODES WITH: the unit's own (<see cref="Tree"/>), else one the context holds for a unit that lowers no tree,
    /// so a member that builds nodes never asks whether it may.</summary>
    public EmitBuilder NodeBuilder => Tree?.Builder ?? (_ownBuilder ??= new EmitBuilder());

    /// <summary>The C# output writer.</summary>
    public CodeWriter Writer { get; } = writer;

    /// <summary>The COMPILATION-scoped WHEN-COMPILED stamp (§2023:15.99.3 RV2) — captured ONCE per
    /// <see cref="ProgramEmitter"/> (one compilation of one run unit), so every unit of the run unit — the
    /// containing compilation unit and its contained source units alike — bakes the SAME constant (r2's second
    /// sentence), while the next compilation in the same process gets a FRESH capture (a
    /// process-static Lazy would hand every subsequent compilation the FIRST one's timestamp). Read LAZILY: the clock is consulted only by a compilation that renders WHEN-COMPILED, so only that compilation's
    /// output — and its recorded inputs — depend on when it ran.</summary>
    public string WhenCompiledStamp => whenCompiledStamp.Value;

    /// <summary>The bound DATA DIVISION model.</summary>
    public DataBindResult Data { get; } = data;

    /// <summary>The THROUGH range carriers as seen from this unit's type, its containers' included (<see cref="RangeCollationFields"/>).</summary>
    public RangeCollationFields RangeCollations { get; } = rangeCollations;

    /// <summary>The METHOD OPTIONS override of the code now emitted (ISO §2023:11.9.4 GR1): a method's own OPTIONS model,
    /// which <c>OoEmitter.EmitMethod</c> pushes over the unit's (<see cref="ConfigurationFacts.Options"/>) around the
    /// method's LOCAL-STORAGE initializers and its whole body (the arithmetic mode and the
    /// intermediate rounding the renderers read) — the emitter's own scope, as <see cref="ProcedureBindState.Options"/>
    /// is the statement binder's. <see cref="CurrentOptions"/> reads it.</summary>
    public Scoped<OptionsModel> Options { get; } = new();

    /// <summary>The OPTIONS model the code now emitted is governed by: the pushed method model, else the unit's, with native
    /// arithmetic in force for the statement or operation now emitted when it is native.</summary>
    public OptionsModel CurrentOptions => Options.Over(Data.Configuration.Options).InForce(NativeArithmeticOperation.Over(false));

    /// <summary>Whether the statement now emitted performs an operation with a native operand under ARITHMETIC IS STANDARD
    ///: <c>StatementEmitter.EmitStatement</c> pushes the flag the binder stamped
    /// (<see cref="BoundStatement.NativeArithmeticOperation"/>), so the renderers read the arithmetic the binder bound the
    /// statement under through <see cref="CurrentOptions"/> (<see cref="OptionsModel.InForce"/>, §2002:8.8.1.3).</summary>
    public Scoped<bool> NativeArithmeticOperation { get; } = new();

    /// <summary>Puts in force the arithmetic the binder decided for the operation <paramref name="e"/> is
    /// (<see cref="WiseOwl.Cobol.Compiler.Binding.Bound.BoundExpr.NativeArithmeticOperation"/>): a statement whose operations disagree
    /// renders each by its own arithmetic (§2002:8.8.1.3). Null for an expression that is no operation of its own.</summary>
    public Scoped<bool>.RestoreScope? InOperationArithmetic(WiseOwl.Cobol.Compiler.Binding.Bound.BoundExpr e) =>
        e.NativeArithmeticOperation is { } native ? NativeArithmeticOperation.Push(native) : null;

    /// <summary>The method scope pushed over the unit's element (<see cref="EnterElement"/>).</summary>
    private readonly Scoped<ElementEmissionScope> _element = new();

    /// <summary>⛔ THE FACTS OF THE SOURCE ELEMENT WHOSE CODE IS NOW EMITTED: the method's, while
    /// <c>OoEmitter.EmitMethod</c> emits its body, else the unit's own, which <c>ProgramEmitter.BeginUnit</c> made with this
    /// context, so no fact of the element emitted before it can be read here.</summary>
    public ElementEmissionScope Element => _element.Over(unitElement);

    /// <summary>Emit the body of a source element nested in this unit, a method, under <paramref name="element"/> until the
    /// returned scope is disposed, which restores every fact of the element it was entered over.</summary>
    public Scoped<ElementEmissionScope>.RestoreScope EnterElement(ElementEmissionScope element) => _element.Push(element);

    /// <summary>⛔ THE LOCAL-STORAGE ROOTS OF THE ACTIVATION BEING INITIALIZED, when it is not the unit's own — an OO
    /// METHOD's. <see cref="Data"/> is the CLASS half's data model, whose <c>LocalStorageRoots</c>
    /// never list a method's LOCAL-STORAGE (it binds into the method's own <c>Binding.LocalRoots</c>), so the §2023:11.9.10.4
    /// GR2 section selection of OPTIONS INITIALIZE could never select one. <c>OoEmitter.EmitMethod</c> sets this
    /// around the method's LOCAL-STORAGE initializers and restores it; null everywhere else.</summary>
    public IReadOnlyList<DataItem>? ActivationLocalRoots { get; set; }

    /// <summary>The RUN-UNIT-scoped unique-name allocator (P7 Step 9a) — the SAME instance rides every per-unit
    /// context of one generated module, so minted temporaries never collide across units.</summary>
    public NameAllocator Names { get; } = names;

    /// <summary>The RUN-UNIT-scoped table of §2023:8.5.1.12 atom arrays — the SAME instance rides every per-unit
    /// context of one generated module, and states each distinct array once as a static field instead of allocating it at
    /// every execution of the statement that names it.</summary>
    public GroupAtomTable Atoms { get; } = atoms;

    /// <summary>⛔ ONE EVALUATION, N STORES — the emitter half of every "… is stored in each data item referenced
    /// by identifier-N <b>in the order specified</b>" rule. ISO §2023:14.9.39.4 GR12 / GR14 / GR16 /
    /// GR18 each state it for a SET format: the address is "identified" once and then stored into every receiver,
    /// with only the RECEIVER's item identification repeated ("done immediately before the value of that data
    /// item is changed"). Declaring the sender's value in a local is what makes the emitted code say that;
    /// pasting the sender's expression text into N stores says the opposite, and a receiver that aliases the
    /// sender then poisons every store after it.
    /// <para>Returns the expression unchanged when there is at most one receiver — the text is emitted once
    /// anyway, so the local would be pure noise. The arithmetic family's <c>ArithmeticEmitter.Snapshot</c> is
    /// the same rule for a §2023:14.7.7 GR4 intermediate, and <c>Binding.Procedure.SendingValueTemp</c> is the same
    /// rule for §2023:14.9.25.4 GR1's intermediate result item, which needs a COBOL description rather than a C#
    /// local because a MOVE's receivers each CONVERT from it.</para></summary>
    /// <param name="expr">The sender's C# expression. It must be a well-typed initializer (never the bare
    /// <c>null</c> literal — a <c>TO NULL</c> sender is a constant and needs no local).</param>
    /// <param name="receivers">How many receiving operands will read it.</param>
    /// <param name="stem">The generated local's name stem, so the emitted C# reads as the statement it came from.</param>
    public string SendOnce(string expr, int receivers, string stem)
    {
        if (receivers <= 1) return expr;
        string tmp = SendOnceName(stem);
        Writer.Line($"var {tmp} = {expr};   // ONE evaluation of the sending operand (ISO §2023:14.9.39.4 GR16)");
        return tmp;
    }

    /// <summary>The name of the local that carries a sender evaluated once: <c>__</c>, <paramref name="stem"/> and the unit's next store-temporary number. The one spelling of it
    /// for the text (<see cref="SendOnce"/>) and the tree (<c>SetNodes</c>).</summary>
    public string SendOnceName(string stem) => $"__{stem}{Names.NextStoreTmp()}";

    /// <summary>⛔ THE COMPILATION'S DISPLAY OVER-PUNCH CONVENTION (kb/Work PB803;
    /// Annex A.1 items 177/178, ISO §2023:13.18.52.4 GR4 / GR5 b) — the CLI's <c>--sign-encoding</c>, read from the ONE
    /// per-compilation context the driver set it on. EVERY emitted <c>NumProfile</c>
    /// (<c>NumProfileTree.Of</c>) and every emitted signed class condition
    /// (<c>ClassConditionRenderer.RenderClass</c>) states it, which is what makes the convention a property of the
    /// COMPILED PROGRAM rather than of the process: two programs of one run unit compiled under different options
    /// each read storage by their own convention, exactly as two vendors' programs do.</summary>
    public SignEncoding SignEncoding => Data.SignEncoding;

    /// <summary>⛔ THE FORM THE COMPILATION'S DISPLAY STATEMENTS GIVE A NUMERIC OPERAND (owner decision
    /// kb/Work PB3467; ISO §2023:14.9.11.4 GR1, Annex A.1 item 56) — the CLI's <c>--numeric-display</c>, read from the ONE
    /// per-compilation context the driver set it on. Read by <c>AcceptDisplayEmitter</c> alone: it reaches DISPLAY's
    /// device conversion and no other character rendering of a numeric item (MOVE's is §2023:14.9.25.4 GR6's).</summary>
    public NumericDisplayForm NumericDisplay => Data.NumericDisplay;

    /// <summary>The trailing collation argument for collated comparison renders — <c>", __COLLATE"</c> (the program's
    /// ONE <c>CobolCollation</c> carrier — a literal-phrase table or a LOCALE sequence) when a
    /// PROGRAM COLLATING SEQUENCE is active (ISO §2023:12.3.6.4 GR11 — relation and condition-name comparisons), else empty
    /// (the native two-argument <c>CobolString.Compare</c> overload).</summary>
    public string CollateArg => Data.Configuration.Collating is null ? "" : $", {ObjectComputerEmit.ProgramCollation}";

    /// <summary>The NATIONAL twin of <see cref="CollateArg"/> — <c>", __COLLATE_NAT"</c> when a NON-native
    /// NATIONAL program collating sequence is active (ISO §2023:12.3.6.4 GR11 / §2023:8.8.4.2.9 — an <c>ALPHABET … FOR
    /// NATIONAL</c> literal phrase; the identity sequences NATIVE/UCS-4 stay null, D-N3), else empty. National
    /// comparisons NEVER take the alphanumeric <c>__COLLATE</c> table (its 256-entry domain would alias national
    /// characters through <c>&amp; 0xFF</c>).</summary>
    public string NatCollateArg => Data.Configuration.NationalCollating is null ? "" : $", {ObjectComputerEmit.NationalProgramCollation}";

    /// <summary>The trailing collation argument a relation between operands of categories
    /// <paramref name="leftCategory"/> and <paramref name="rightCategory"/> takes — <see cref="CollateArg"/>,
    /// <see cref="NatCollateArg"/> or nothing — chosen through the ONE comparison-class rule
    /// (<c>CollatingSelection.ForComparison</c>): §2023:8.8.4.2.7 collates an alphanumeric comparison, §2023:8.8.4.2.9 a
    /// national one under the national sequence, and §2023:8.8.4.2.8 / §2023:8.8.4.2.4 collate NEITHER a boolean nor a
    /// numeric comparison — a boolean operand under the alphanumeric weight table would let an alphabet that
    /// reorders '0' and '1' invert a boolean test.
    /// <para>⛔ BOTH operands, always. A comparison's rule is not a property of one side: §2023:8.8.4.2.5 makes a
    /// numeric-DISPLAY operand compared with an alphanumeric one an ALPHANUMERIC comparison, so asking only the
    /// numeric side returns "no sequence" and silently drops the PROGRAM COLLATING SEQUENCE (NIST
    /// NC215A `IF NINE-DU-9V0-1 &lt; SPACE`). Pass each item's OPERAND picture's (<c>DataItem.OperandPic</c>)
    /// category, so a bit / national GROUP is classified as the elementary operand §2023:13.18.29.4 GR1b/GR2b makes
    /// it; a figurative constant has no category of its own and takes its context's (§2023:8.3.3.6.4 GR1).</para></summary>
    public string CollateArgFor(PicCategory? leftCategory, PicCategory? rightCategory) =>
        CollatingSelection.ForComparison(leftCategory, rightCategory) switch
        {
            CollatingClass.National => NatCollateArg,
            CollatingClass.Alphanumeric => CollateArg,
            _ => "",
        };

    /// <summary>The editing-config suffix for a generated <c>CobolEdit</c> call over <paramref name="pic"/>'s
    /// mask (named arguments, composing after any <c>blankWhenZero:</c>): the mask's currency STRING when it is
    /// not the single character <c>$</c> (ISO §2023:12.3.7.4 GR13 — the mask itself is canonical, its symbol already
    /// <c>$</c>; <c>PictureAnalyzer</c> recorded the string on <see cref="PicInfo.CurrencyString"/>, so a unit with
    /// SEVERAL currency signs edits each item with ITS string — AR-15.68.3-3) and DECIMAL-POINT IS
    /// COMMA when set (GR14). Empty under the default config, so the generated code of an ordinary program is
    /// unchanged. The ONE producer of these arguments — used by the orchestrator's MOVE/arithmetic edited stores,
    /// ACCEPT/STRING's edited receivers and the renderer's DeEdit, over BOTH numeric-edited forms (fixed-point
    /// <c>Format</c>/<c>TryFormat</c>/<c>DeEdit</c> and floating-point <c>FormatFloatStore</c>/<c>TryFormatFloat</c>/
    /// <c>DeEditFloat</c>).
    /// <para>⛔ It also carries the item's PICTURE EDITING rules (<see cref="RuntimeApi.EditsArg"/>). They were a
    /// SEPARATE suffix every caller had to remember to append, and the two floating-point arms were exactly the
    /// callers that did not — harmless only while COBOL1658 refused every EDITING phrase on that form; once the
    /// IS form is admitted (§2023:13.18.40.3 SR12 bars only the FOR form's extended symbols) a dropped
    /// suffix renders the mask LETTER. One producer, so the next edited-store site cannot drop it.</para></summary>
    public string EditCfg(PicInfo? pic) =>
        // A format-2 (LOCALE) item takes NEITHER argument: the currency string is the LOCALE's (§2023:13.18.40.5 GR9)
        // and DECIMAL-POINT IS COMMA has no effect on locale editing (§2023:12.3.7.4 GR14) — and CobolLocaleEdit's
        // signature has no such parameters, so leaking either is a generated-code CS1739.
        pic?.LocaleEdit is not null ? ""
        : (pic?.CurrencyString is { } cur
            ? $", currencyString: {CSharpLiteral.Format(cur, quote: true)}" : "")
        + (pic?.DecimalPointIsComma == true ? ", commaMode: true" : "")
        + RuntimeApi.EditsArg(pic?.EditingRules);

    // FigFill lives in FigurativeConstants since P7 Step 4 (the ONE figurative service).
}

/// <summary>
/// A rendered numeric expression: a C# <c>long</c>-valued expression holding the UNSCALED value, plus its fractional
/// <see cref="Scale"/> (the implied decimal position). The pair lets the backend align scales (ISO §2023:8.8.1).
/// </summary>
/// <param name="Dec">True when <see cref="Expr"/> is a STANDARD-DECIMAL intermediate (<c>CobolDec</c>-typed,
/// §2023:8.8.1.5) — <see cref="Scale"/> is then meaningless (the SDIDI carries its own exponent).</param>
/// <param name="Real">True when <see cref="Expr"/> is a C#-<c>double</c>-typed FLOATING-POINT intermediate (D16 —
/// any expression with a float operand evaluates in IEEE binary64); <see cref="Scale"/> is 0 and unused. <c>Real</c>
/// and <see cref="Dec"/> are mutually exclusive.</param>
/// <param name="U">True when <see cref="Expr"/> is a <c>UInt128</c>-typed UNSIGNED-WIDE intermediate (kb/Work
/// R10): a 16-byte unsigned COMP-5 item's field read, or a folded literal beyond <see cref="Int128.MaxValue"/>
/// (the HIGHEST-ALGEBRAIC container bound, §2023:15.43.4 RV2). The VALUE paths (store, display, relation) keep the
/// full [0, 2^128) range via the runtime's <c>UInt128</c> overloads; the ARITHMETIC paths funnel through
/// <c>CobolNum.Widen</c> (loud beyond the documented Int128 intermediate — CONFORMANCE.md DOC-A.1-123), never a
/// silent wrap. Mutually exclusive with <see cref="Dec"/> and <see cref="Real"/>.</param>
/// <param name="Approximate">Only with <see cref="Real"/>: the binary64 is an implementor-defined APPROXIMATION the
/// ENGINE produced — a floating-math function's returned value (§2023:15.4.1: "the characteristics and representation of
/// the returned value are defined by the implementor"), a non-integer native power (§2023:8.8.1.3: under native arithmetic the method of evaluation is the implementor's) — and not the content
/// of a floating-point data item or a floating-point carrier literal. The distinction is the lane's whole
/// question: an operand "described with usage float-long" brings its expression into IEEE binary64
/// (§2023:14.9.2.4 GR4's exemption for ADD, §2023:14.9.44.4 GR4's for SUBTRACT, numeric design D16 for the rest), but a returned value is described with no usage at all, so
/// beside fixed-point operands nothing licenses binary64 (for ADD / SUBTRACT: "enough places shall be carried so as
/// not to lose significant digits") and <c>NumericRenderer.CombineCore</c> lifts it to the SDIDI through the
/// shortest-round-trip conversion (<c>CobolDec.FromApproximation</c>: an engine-produced approximation is not a float
/// data item, whose own float→SDIDI conversion of §2023:8.8.1.5.1 is <c>CobolDec.FromBinary64</c>) instead of
/// dragging <c>13.2</c> into binary64 (where it is 13.199999999999999 and a truncating store gives 17.1 for
/// <c>13.2 + FUNCTION SQRT(16)</c>).</param>
/// <param name="Digits">An UPPER BOUND on the decimal digits of the UNSCALED value of an exact (non-<see cref="Dec"/>,
/// non-<see cref="Real"/>) operand, or 0 when it is not known. The bound is what lets the
/// renderer decide at COMPILE time whether an operation on scaled <see cref="Int128"/> values can leave the
/// carrier — a product of an N-digit and an M-digit unscaled value is below 10^(N+M) — and fall to the SDIDI,
/// whose exponent is carried at run time, exactly where it can and never otherwise. Producers that know it set it
/// (a field read: the PICTURE's digit count; a literal: its digit count; the exact additive, multiplicative and
/// aligned results derived from those, and a nested quotient's from its operands' bounds); every other producer leaves
/// it 0, and an operation on it then assumes the bound of the <see cref="Int128"/> that carries it, 39 digits
/// (<c>PicInfo.CarrierDigitBound</c>).</param>
/// <param name="Wide">True when <see cref="Expr"/> is a <c>CobolWide</c>-typed EXACT 256-bit intermediate of the NATIVE
/// lane: the unscaled value at the compile-time <see cref="Scale"/>, with <see cref="Digits"/> its
/// (always known, at most <c>CobolWide.MaxDigits</c>) magnitude bound. ⛔ IT NEVER LEAVES <c>NumericRenderer</c>: the
/// renderer's public entries settle it — into the receiver's scale and mode at a final transfer, into the SDIDI
/// otherwise (or the consumer opts in with <c>keepWide</c> and settles it itself) — so it is deliberately NOT a
/// <see cref="NumXCarrier"/>, and <see cref="Carrier"/> throws on it. Mutually exclusive with <see cref="Dec"/>,
/// <see cref="Real"/>, <see cref="U"/> and <see cref="Exact"/>.</param>
/// <param name="Precision">The fraction digits the value's operands carry when they differ from <see cref="Scale"/> (a
/// nested quotient's guard digits are not among them), or <c>null</c> when they are the scale; read through
/// <see cref="FractionPrecision"/>. ⛔ For a <see cref="Dec"/> value (whose <see cref="Scale"/> is a placeholder 0)
/// <c>null</c> means the precision is known only at RUN TIME (<see cref="RuntimePrecision"/>).</param>
/// <param name="WithPrecision">Only with <see cref="RuntimePrecision"/>: the SAME value as a C# expression of type
/// <c>CobolDecWithPrecision</c>, the SDIDI value paired with the precision its operands carry, built for a nested
/// quotient that reads it. It is an ALTERNATIVE spelling of <see cref="Expr"/>,
/// never an addition: a consumer emits exactly one of the two, so the operands are evaluated once either way, and a
/// consumer that rewrites <see cref="Expr"/> drops it. <c>null</c> on a runtime-precision value means the precision is
/// the fraction digits the value is held at (<c>CobolDecWithPrecision.Own</c>: a NUMVAL value's written places, a power's
/// or a function's result's).</param>
/// <param name="Exact">True when <see cref="Expr"/> is a <c>CobolExact</c>-typed EXACT value of the NATIVE lane whose scale only
/// the run time knows: the sum, difference or product of an exact wide intermediate and an SDIDI-carried operand
/// (a floating-point literal, a power, a function's SDIDI value), the nested quotient of such a pair, and every sum, difference,
/// product, nested quotient and negation over one. It is exact on the 256-bit form at its run-time scale and the SDIDI past it
/// (<c>CobolExact.Add</c>, <c>CobolExact.DivTruncated</c>). Like <see cref="Wide"/> it
/// NEVER LEAVES <c>NumericRenderer</c> unsettled: the public entries settle it (<c>NumericRenderer.Settle</c>), a keepWide
/// consumer settles it itself, and <see cref="Carrier"/> throws on it. <see cref="Scale"/> is a placeholder 0 and
/// <see cref="Digits"/> 0; <see cref="Precision"/> is the compile-time precision when every operand's is known, and <c>null</c>
/// when only the run time knows it (the value carries it: <c>CobolExact.ImageWithPrecision</c>). Mutually exclusive with
/// <see cref="Dec"/>, <see cref="Real"/>, <see cref="U"/> and <see cref="Wide"/>.</param>
internal readonly record struct NumX(EmitExpr Node, int Scale, bool Dec = false, bool Real = false, bool U = false,
    bool Approximate = false, int Digits = 0, bool Wide = false, int? Precision = null, EmitExpr? WithPrecision = null,
    bool Exact = false)
{
    /// <summary>⛔ THE VALUE AS TEXT, for a consumer that is not converted yet: the node as a hole (<see cref="EmitHole.Text"/>), which the C# printer prints as the node's C#. A
    /// text a consumer assigns (<c>x with { Expr = … }</c>) enters the tree through <see cref="NumXText"/>, typed by this value's carrier. The text door dies with the
    /// consumers' conversion (the switchover).</summary>
    public string Expr
    {
        // a node that is only a consumer's own text goes back out as that text, so text passing through the value is the text it was
        get => Node is UnconvertedExpr { Recording: [{ Kind: RecordedKind.Line, Text: { } plain } line] } && line.Holes.IsDefaultOrEmpty ? plain : EmitHole.Text(Node);
        init => Node = NumXText.Wrap(value, Dec, Real, U, Wide, Exact);
    }

    /// <summary>A value an unconverted producer wrote as C# text (an intrinsic function's body, a snapshot's name): the text enters the tree through <see cref="NumXText"/>, typed by
    /// the carrier its flags name. <paramref name="WithPrecision"/> is the same text spelling of the paired value.</summary>
    public NumX(string Expr, int Scale, bool Dec = false, bool Real = false, bool U = false, bool Approximate = false, int Digits = 0, bool Wide = false,
        int? Precision = null, string? WithPrecision = null, bool Exact = false)
        : this(NumXText.Wrap(Expr, Dec, Real, U, Wide, Exact), Scale, Dec, Real, U, Approximate, Digits, Wide, Precision,
            WithPrecision is null ? null : NumXText.WrapWithPrecision(WithPrecision), Exact)
    {
    }

    /// <summary>⛔ AN SDIDI VALUE WHOSE PRECISION ONLY THE RUN TIME KNOWS: a
    /// <see cref="Dec"/> with no compile-time <see cref="Precision"/>, such as a NUMVAL value, a power formed on the SDIDI or
    /// a function's result, and every operation over one. Its precision is NOT its placeholder scale 0: giving it 0 would make
    /// `IF FUNCTION NUMVAL ("0.000000000000001") / 2 > 0` truncate the quotient at 14 places, to zero.
    /// <see cref="FractionPrecision"/> refuses it; a nested quotient reads it through <see cref="WithPrecision"/>.</summary>
    public bool RuntimePrecision => Dec && Precision is null;

    /// <summary>⛔ THE FRACTION DIGITS THE VALUE'S OPERANDS CARRY, which is not always its <see cref="Scale"/>
    /// (numeric design D2). A nested quotient on the scaled lane is carried at its operands' precision plus the guard
    /// digits of <c>NumericRenderer.Divide</c>, and those guard digits are a property of the CARRIER, not of the value: the
    /// next quotient derives its own working scale from this, never from <see cref="Scale"/>, or the guard digits
    /// compound with the expression's depth (14, 28, 42 …) until a value of 1 leaves the Int128 carrier. <c>null</c> (every
    /// value no quotient produced) means it IS the scale; the exact sum, product, negation and power of a value that
    /// has one carry theirs (the larger, the sum, the same, the multiple), as their scales do. ⛔ A
    /// <see cref="RuntimePrecision"/> value has no compile-time precision, and asking for one is a compiler defect.</summary>
    public int FractionPrecision => Precision ?? (Dec || Exact
        ? throw new InvalidOperationException("an SDIDI or run-time-scaled exact value's precision is known only at run time (NumX.RuntimePrecision)")
        : Scale);

    /// <summary>WHICH carrier <see cref="Expr"/> is typed as — the one question every total-over-carriers dispatch
    /// (<c>IntrinsicRenderer.IntegerIntake</c>, the landings, the stores) asks, answered once from the mutually
    /// exclusive flags. <see cref="NumXCarrier"/> is the enumeration a drift test walks to prove such a dispatch
    /// accepts every carrier the renderer can produce.</summary>
    public NumXCarrier Carrier => Wide || Exact ? throw new InvalidOperationException(
            "an exact intermediate (NumX.Wide, NumX.Exact) is settled inside NumericRenderer and is not a carrier a consumer dispatches on (kb/Work PB1900, PB4575)")
        : U ? NumXCarrier.UnsignedWide : Dec ? NumXCarrier.Sdidi : Real ? NumXCarrier.Binary64 : NumXCarrier.Scaled;
}

/// <summary>The carriers a <see cref="NumX"/> expression can be typed as (see <see cref="NumX.Carrier"/>): the exact
/// scaled <see cref="Int128"/>, the unsigned-wide <c>UInt128</c> lane, the <c>CobolDec</c> SDIDI, and binary64.</summary>
internal enum NumXCarrier { Scaled, UnsignedWide, Sdidi, Binary64 }

/// <summary>Small text utilities shared by every backend emitter: loud-failure guards, literal escaping, and the
/// numeric-literal → unscaled-<c>long</c> conversions.</summary>
internal static class EmitText
{
    /// <summary>A C# statement that fails loud at run time for an unsupported construct (DESIGN §1.4).</summary>
    public static string LoudStmt(string feature) => $"{RuntimeApi.Access.NotImplementedRun}({CsLiteral(feature)});";

    /// <summary><see cref="LoudStmt(string)"/> as an emit-tree node, its one node form: the statement <c>NotImplemented.Run(feature)</c>.</summary>
    public static Tree.ExprStmt LoudStmt(Tree.EmitBuilder b, string feature) =>
        b.Do(b.Call(Tree.RuntimeRefs.NotImplemented.Run, null, b.Constant(new Tree.PrimitiveType(Tree.Primitive.String), feature)));

    /// <summary>A C# expression (typed <paramref name="csType"/>) that fails loud at run time when reached.</summary>
    public static string LoudValue(string csType, string feature) =>
        $"{RuntimeApi.Access.NotImplementedValue}<{csType}>({CsLiteral(feature)})";

    /// <summary>Render a .NET string as a safely-escaped C# string literal.</summary>
    public static string CsLiteral(string value) => CSharpLiteral.Format(value, quote: true);

    /// <summary>Render a char as a C# char literal, ALWAYS in the <c>'\uXXXX'</c> escape form. One form for every
    /// character means the NUL, the space and U+FFFF — the three the §2023:11.9.10.4 GR5 fill map produces — need no
    /// per-character casing, and no emitted literal can ever contain a raw control character or a quote.</summary>
    public static string CsCharLiteral(char c) => $"'\\u{(int)c:X4}'";

    /// <summary>The C# expression evaluating to file <paramref name="f"/>'s runtime connector key — the ONE way a
    /// connector is addressed at OPEN/READ/WRITE/CLOSE/registration/STATUS/USE-selection (feedback_one_mechanism_per_job).
    /// For a program, EXTERNAL or SD file it is the qualified-name literal; for a per-object instance or factory file
    /// (M2-OO-1i; ISO §2023:9.3.9) it is the object's minted-key field <c>this.__fkey_X</c> (ISO §2023:9.3.1 — one connector per object
    /// instance). Until an instance file sets <see cref="FileModel.InstanceKeyField"/> this is byte-identical to
    /// <c>CsLiteral(f.CobolName)</c>, so routing every connector-key site through this helper is behaviour-neutral
    /// for all existing files (the refactor is proven by the full battery, not a new golden).</summary>
    public static string FileKeyExpr(FileModel f) =>
        f.InstanceKeyField is { } fld ? $"this.{fld}" : CsLiteral(f.CobolName);

    /// <summary>The character value of a figurative <c>ALL literal-1</c> in a WIDTH-SPECIFIED context (a VALUE clause /
    /// a fixed-length receiver / a compared-with operand; ISO §2023:8.3.3.6.4 GR2): the literal is repeated character by
    /// character until its length is ≥ <paramref name="width"/>, then truncated from the right to <paramref
    /// name="width"/> (or 1, whichever is greater). An empty literal yields spaces. (A length-UNSPECIFIED context —
    /// DISPLAY / STOP / STRING — uses the literal once per GR3c, NOT this.)
    /// <para>⛔ THE RULE ITSELF LIVES IN THE RUNTIME (<c>CobolString.FigToWidth</c>) — a relation
    /// condition sizes the same figurative at RUNTIME (the associated operand may be a reference-modified or
    /// function-result item whose character-position count is not a compile-time property), and the constant fold
    /// must not be a second copy of GR2 that can drift from it. The call goes through
    /// <see cref="RuntimeApi.FigToWidthFold"/> rather than naming the runtime type here, because the P7 Step 4b
    /// ratchet makes <c>RuntimeApi</c> the ONE CodeGen file that names the runtime.</para></summary>
    public static string RepeatToWidth(string literal, int width) => RuntimeApi.FigToWidthFold(literal, width);

    // The ALL literal-1 form (ISO §2023:8.3.3.6.2 Format 6 / §2023:8.3.3.6.4 GR9) is not forwarded from here: every
    // CodeGen reader of a VALUE / level-88 operand asks FigurativeConstants.Classify, which parts Formats 1-5
    // from Format 6 in ONE place and delegates the Format-6 half to CobolLiteral.AllLiteralRaw.
    // A forward is a second name for a rule.

    /// <summary>Render a numeric literal as a scaled integer: its digits as the unscaled value, its fractional
    /// digit count as the scale (e.g. <c>"3.5"</c> → <c>(35L, 1)</c>, <c>"-12"</c> → <c>(-12L, 0)</c>). A literal
    /// wider than 18 digits (legal to 31, ISO §2023:8.3.3.3.2 — the 2002+ wide tier) emits an <c>Int128.Parse</c>
    /// since C# has no Int128 literal form.
    /// <para>⛔ A FLOATING-POINT literal is a scaled integer TOO (<c>NumericLiteral.TryUnscaledParts</c>, ISO §2023:8.3.3.3.3
    /// rule 5) and this helper's contract IS that pair. Returning the literal's own source text as a
    /// binary64 <c>Real</c> NumX is not a scaled integer at all, and the two consumers that render an
    /// OPERAND through this helper — the CALL argument lane and the INVOKE argument lane — would then hand a C#
    /// <c>double</c> to a <c>ManagedPointer&lt;long|Int128&gt;.Cell(…)</c>: the generated C# would not compile, so
    /// conforming source would be rejected by a RAW ROSLYN CS1503 with no COBOL diagnostic at all.</para>
    /// <para>⛔ THIS IS NOT THE ARITHMETIC LANE. <c>NumericRenderer.LiteralNum</c> takes a canonical
    /// floating-point literal onto the SDIDI (<c>Dec</c>) lane BEFORE it reaches here (owner decision D-B), so
    /// the §2023:8.8.1.3 intermediate-lane determination is untouched by this rendering; only a literal that is not
    /// canonical at all — which the binder has already diagnosed — still falls through to the <c>Real</c>
    /// form.</para></summary>
    public static NumX UnscaledLit(string text)
    {
        var k = NumNodes.Shared;
        using var scope = k.B.Family(EmitFamily.NumericExpressions);
        if (!WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryUnscaledParts(text, out string digits, out int scale))
            // a floating-point literal's own text is a binary64 constant (the literal the source wrote, read exactly as C# reads it)
            return new NumX(k.B.Constant(new PrimitiveType(Primitive.Double), double.Parse(text.Trim().TrimStart('+'), System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture)), 0, Real: true);
        var literal = k.IntLiteral(digits, out bool u);
        return new NumX(literal, scale, U: u, Digits: WiseOwl.Cobol.Frontend.Common.NumericLiteral.UnscaledDigitBound(digits));
    }

    /// <summary>The C# literal for an unscaled integer digit string: <c>…L</c> while it fits <see cref="long"/>
    /// (≤18 digits), else <c>Int128.Parse("…")</c>.</summary>
    public static string IntLiteral(string signedDigits) => IntLiteralX(signedDigits).Text;

    /// <summary>The carrier-aware form of <see cref="IntLiteral"/>. A SOURCE literal never exceeds 31 digits
    /// (ISO §2023:8.3.3.3.2), but a COMPILER-SYNTHESIZED literal can: the HIGHEST-ALGEBRAIC fold of a 16-byte
    /// unsigned COMP-5 container is 2^128−1 (39 digits, §2023:15.43.4 RV2 — kb/Work R10 F73; the old unconditional
    /// <c>Int128.Parse</c> threw <c>OverflowException</c> at run time). A positive magnitude beyond
    /// <see cref="Int128.MaxValue"/> renders as <c>UInt128.Parse</c> and is flagged unsigned-wide (<c>U</c>) so
    /// the renderer routes it down the unsigned lane. (A NEGATIVE value never needs it — the most negative fold,
    /// −2^127, is exactly <see cref="Int128.MinValue"/>.)</summary>
    internal static (string Text, bool U) IntLiteralX(string signedDigits)
    {
        var c = IntLiteralCore(signedDigits);
        return (c.Text, c.U);
    }

    /// <summary>⛔ THE ONE carrier decision for an unscaled integer literal — the rendered C# text, the
    /// unsigned-wide flag, and the C# CARRIER TYPE that text is typed as, decided TOGETHER so they cannot
    /// disagree. The CALL / INVOKE argument lanes need the third fact: a <c>CobolArg</c>'s cell is a
    /// <c>ManagedPointer&lt;T&gt;</c> and <c>T</c> has to be the type the rendered expression actually has.
    /// <para>The cell type is not re-derived at the call site from a SOURCE-TEXT digit
    /// count: that counts a floating-point literal's EXPONENT digits as significand digits — <c>1.5E+3</c>
    /// "has 3 digits", so the site would ask for a <c>long</c> cell and hand it a <c>double</c> expression. Two
    /// derivations of one fact disagree. Deriving the carrier HERE, from the same magnitude test that
    /// chooses the rendering, is what makes the next carrier tier automatic instead of a second edit.</para></summary>
    internal static (string Text, bool U, string Carrier) IntLiteralCore(string signedDigits)
    {
        string mag = signedDigits.TrimStart('-').TrimStart('0');
        if (mag.Length <= 18) return ($"{signedDigits}L", false, "long");
        if (signedDigits.StartsWith('-') || mag.Length < 39
            || System.Numerics.BigInteger.Parse(mag) <= (System.Numerics.BigInteger)Int128.MaxValue)
            return ($"Int128.Parse(\"{signedDigits}\")", false, "Int128");
        return ($"UInt128.Parse(\"{signedDigits}\")", true, "UInt128");
    }

    /// <summary>The signed digit string of a numeric literal's UNSCALED value at <paramref name="scale"/> fractional digits, the
    /// value a node states as a constant (kb/Work PB6882) — e.g. <c>"3.5"</c> at scale 2 → <c>350</c>, <c>"12"</c> at scale 0 →
    /// <c>12</c>. A NEGATIVE scale (a PICTURE-P trailing-scaled item, e.g. <c>99P(4) VALUE 990000</c> at scale −4 → <c>99</c>) drops
    /// the low <c>|scale|</c> integer digits (the stored value is a multiple of 10^|scale|).</summary>
    internal static string UnscaledDigitsAtScale(string raw, int scale)
    {
        string t = raw.Trim().TrimStart('+');
        bool neg = t.StartsWith('-');
        if (neg) t = t[1..];
        int dot = t.IndexOf('.');
        string intPart = dot < 0 ? t : t[..dot];
        string fracPart = dot < 0 ? "" : t[(dot + 1)..];
        string digits;
        if (scale >= 0)
        {
            if (fracPart.Length < scale) fracPart = fracPart.PadRight(scale, '0');
            else if (fracPart.Length > scale) fracPart = fracPart[..scale];
            digits = intPart + fracPart;
        }
        else
        {
            // Negative scale: the implied point sits |scale| positions right of the stored digits, so the low
            // |scale| integer digits are dropped (they are the assumed-zero P positions).
            string all = intPart + fracPart;
            int drop = -scale;
            digits = all.Length > drop ? all[..^drop] : "0";
        }
        digits = digits.TrimStart('0');
        return $"{(neg ? "-" : "")}{(digits.Length == 0 ? "0" : digits)}";
    }
}
