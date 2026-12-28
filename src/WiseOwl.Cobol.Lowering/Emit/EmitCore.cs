// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The shared spine the decomposed backend emitters/renderers cooperate over: the
/// bound DATA DIVISION model (<see cref="Data"/>), plus the derived
/// SPECIAL-NAMES render config and the run-unit-scoped tables. It holds no receiver state: the receiver a numeric
/// render is computed for travels by parameter (<see cref="ReceiverContext"/>), so it cannot go stale here.
/// </summary>
internal sealed class EmitContext(DataBindResult data, NameAllocator names, GroupAtomTable atoms, EditMaskTable masks, MethodResolutionTable resolution,
    Lazy<string> whenCompiledStamp, RangeCollationFields rangeCollations, ElementEmissionScope unitElement, TreeEmission? tree = null, string? unitType = null)
{
    /// <summary>The name of the type the unit's static members (its numeric profiles) belong to: the program class a <see cref="Tree"/> stands in, the class or interface an OO unit emits into,
    /// or a host entry's class, whose data <c>ProgramEmitter</c> emits with the entry class as its unit (the profile a seed names); null only where no unit is open,
    /// and a seed that names a profile there is refused.</summary>
    public string? UnitType { get; } = tree?.SelfType ?? unitType;

    /// <summary>The unit's emit-tree builder and place builder (<see cref="TreeEmission"/>), or null for a unit that stands in no program class.</summary>
    public TreeEmission? Tree { get; } = tree;

    /// <summary>The unit's emit tree, for a member that builds only as nodes: every program class and OO class half lowers one, so its absence is a defect <paramref name="who"/>
    /// reports by name.</summary>
    public TreeEmission RequiredTree(string who) => Tree ?? throw new InvalidOperationException($"{who}: the unit has no emit tree (every program class and OO class half has one)");

    private EmitBuilder? _ownBuilder;

    /// <summary>The builder the code now emitted writes nodes with: the unit's own (<see cref="Tree"/>), else one the context holds for a unit that lowers no tree,
    /// so a member that builds nodes never asks whether it may.</summary>
    public EmitBuilder NodeBuilder => Tree?.Builder ?? (_ownBuilder ??= new EmitBuilder());

    /// <summary>The COMPILATION-scoped WHEN-COMPILED stamp (§2023:15.99.3 RV2), captured once per
    /// <see cref="ProgramEmitter"/> (one compilation of one run unit), so every unit of the run unit, the
    /// containing compilation unit and its contained source units alike, bakes the same constant (that rule's second
    /// sentence), while the next compilation in the same process gets a fresh capture (a
    /// process-static Lazy would hand every subsequent compilation the first one's timestamp). Read lazily: the clock is consulted only by a compilation that renders WHEN-COMPILED, so only that compilation's
    /// output (and its recorded inputs) depend on when it ran.</summary>
    public string WhenCompiledStamp => whenCompiledStamp.Value;

    /// <summary>Each held value by its ordinal (<c>NumericRenderer.Hold</c>): the local its last step declared, the facts of the value, and whether the local pairs it with its
    /// run-time precision.</summary>
    public Dictionary<int, (Local Local, NumCarrier Carrier, bool WithPrecision)> HeldValues { get; } = [];

    /// <summary>The held values whose operands are evaluated and whose operators are not (<see cref="HoldPart.Operands"/>), by their ordinals.</summary>
    public Dictionary<int, NumX> HeldOperands { get; } = [];

    /// <summary>The bound DATA DIVISION model.</summary>
    public DataBindResult Data { get; } = data;

    private DataEmitter? _dataDivision;

    /// <summary>The one DATA DIVISION emitter of the unit, built on first use: every reader of a VALUE recipe, a cell seed or a field shares
    /// its <see cref="PhysicalModel"/> memo, so the storage forest is laid out once per unit.</summary>
    public DataEmitter DataDivision => _dataDivision ??= new DataEmitter(this);

    /// <summary>The THROUGH range carriers as seen from this unit's type, its containers' included (<see cref="RangeCollationFields"/>).</summary>
    public RangeCollationFields RangeCollations { get; } = rangeCollations;

    /// <summary>The METHOD OPTIONS override of the code now emitted (ISO §2023:11.9.4 GR1): a method's own OPTIONS model,
    /// which <c>MethodEmitter.EmitMethod</c> pushes over the unit's (<see cref="ConfigurationFacts.Options"/>) around the
    /// method's LOCAL-STORAGE initializers and its whole body (the arithmetic mode and the
    /// intermediate rounding the renderers read), the emitter's own scope, as <c>ProcedureBindState.Options</c>
    /// is the statement binder's. <see cref="CurrentOptions"/> reads it.</summary>
    public Scoped<OptionsModel> Options { get; } = new();

    /// <summary>The OPTIONS model the code now emitted is governed by: the pushed method model, else the unit's, with native
    /// arithmetic in force for the statement or operation now emitted when it is native.</summary>
    public OptionsModel CurrentOptions => Options.Over(Data.Configuration.Options).InForce(NativeArithmeticOperation.Over(false));

    /// <summary>Whether the statement now emitted performs an operation with a native operand under ARITHMETIC IS STANDARD:
    /// <c>StatementEmitter.EmitStatement</c> pushes the flag the binder stamped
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

    /// <summary>The facts of the source element whose code is now emitted: the method's, while
    /// <c>MethodEmitter.EmitMethod</c> emits its body, else the unit's own, which <c>ProgramEmitter.BeginUnit</c> made with this
    /// context, so no fact of the element emitted before it can be read here.</summary>
    public ElementEmissionScope Element => _element.Over(unitElement);

    /// <summary>Emit the body of a source element nested in this unit, a method, under <paramref name="element"/> until the
    /// returned scope is disposed, which restores every fact of the element it was entered over.</summary>
    public Scoped<ElementEmissionScope>.RestoreScope EnterElement(ElementEmissionScope element) => _element.Push(element);

    /// <summary>The LOCAL-STORAGE roots of the activation being initialized, when it is not the unit's own: an OO
    /// METHOD's. <see cref="Data"/> is the CLASS half's data model, whose <c>LocalStorageRoots</c>
    /// never list a method's LOCAL-STORAGE (it binds into the method's own <c>Binding.LocalRoots</c>), so the §2023:11.9.10.4
    /// GR2 section selection of OPTIONS INITIALIZE could never select one. <c>MethodEmitter.EmitMethod</c> sets this
    /// around the method's LOCAL-STORAGE initializers and restores it; null everywhere else.</summary>
    public IReadOnlyList<DataItem>? ActivationLocalRoots { get; set; }

    /// <summary>The RUN-UNIT-scoped allocator of the names the lowering numbers (<see cref="NameAllocator"/>): the same instance rides every per-unit context of one generated
    /// module, so a number a construct takes never repeats across units. One evaluation, N stores: a several-receiver SET's sender evaluated once (ISO §2023:14.9.39.4 GR12,
    /// GR14, GR16, GR18: the address is "identified" once and then stored into every receiver) is a local of a <see cref="NameSequence.StoreTemporary"/> stem
    /// (<see cref="NameStems.SetPointerOnce"/> and its siblings), as the arithmetic family's §2023:14.7.7 GR4 snapshot is.</summary>
    public NameAllocator Names { get; } = names;

    /// <summary>The RUN-UNIT-scoped table of §2023:8.5.1.12 atom arrays: the same instance rides every per-unit
    /// context of one generated module, and states each distinct array once as a static field instead of allocating it at
    /// every execution of the statement that names it.</summary>
    public GroupAtomTable Atoms { get; } = atoms;

    /// <summary>The RUN-UNIT-scoped table of what activations compare at run time, one instance as <see cref="Atoms"/> is.</summary>
    public MethodResolutionTable Resolution { get; } = resolution;

    /// <summary>The RUN-UNIT-scoped table of the edited items' masks, one instance as <see cref="Atoms"/> is.</summary>
    public EditMaskTable Masks { get; } = masks;

    /// <summary>The compilation's DISPLAY over-punch convention (
    /// Annex A.1 items 177/178, ISO §2023:13.18.52.4 GR4 / GR5 b): the CLI's <c>--sign-encoding</c>, read from the one
    /// per-compilation context the driver set it on. Every emitted <c>NumProfile</c>
    /// (<c>NumProfileTree.Of</c>) and every emitted signed class condition
    /// (<c>ClassConditionRenderer.RenderClass</c>) states it, which is what makes the convention a property of the
    /// compiled program rather than of the process: two programs of one run unit compiled under different options
    /// each read storage by their own convention, exactly as two vendors' programs do.</summary>
    public SignEncoding SignEncoding => Data.SignEncoding;

    /// <summary>The form the compilation's DISPLAY statements give a numeric operand (ISO §2023:14.9.11.4 GR1, Annex A.1 item 56):
    /// the CLI's <c>--numeric-display</c>, read from the one
    /// per-compilation context the driver set it on. Read by <c>AcceptDisplayEmitter</c> alone: it reaches DISPLAY's
    /// device conversion and no other character rendering of a numeric item (MOVE's is §2023:14.9.25.4 GR6's).</summary>
    public NumericDisplayForm NumericDisplay => Data.NumericDisplay;

}

/// <summary>
/// A rendered numeric expression: the node that holds the value and what carries it (<see cref="NumCarrier"/>). A carrier with a scale holds the unscaled value, so the pair
/// lets the backend align scales (ISO §2023:8.8.1).
/// </summary>
/// <param name="Node">The expression that holds the value, unscaled when the carrier has a scale.</param>
/// <param name="Carrier">The carrier <see cref="Node"/> is typed as.</param>
/// <param name="WithPrecision">Only with <see cref="RuntimePrecision"/>: the same value as a C# expression of type
/// <c>CobolDecWithPrecision</c>, the SDIDI value paired with the precision its operands carry, built for a nested
/// quotient that reads it. It is an alternative spelling of <see cref="Node"/>,
/// never an addition: a consumer emits exactly one of the two, so the operands are evaluated once either way, and a
/// consumer that rewrites <see cref="Node"/> drops it. <c>null</c> on a runtime-precision value means the precision is
/// the fraction digits the value is held at (<c>CobolDecWithPrecision.Own</c>: a NUMVAL value's written places, a power's
/// or a function's result's).</param>
internal readonly record struct NumX(EmitExpr Node, NumCarrier Carrier, EmitExpr? WithPrecision = null)
{
    /// <summary>An exact integer of the scaled lane at <paramref name="scale"/> whose digit bound is not known.</summary>
    public NumX(EmitExpr node, int scale) : this(node, new ScaledCarrier(scale)) { }

    /// <inheritdoc cref="NumCarrier.Scale"/>
    public int Scale => Carrier.Scale;

    /// <inheritdoc cref="NumCarrier.Digits"/>
    public int Digits => Carrier.Digits;

    /// <inheritdoc cref="NumCarrier.Precision"/>
    public int? Precision => Carrier.Precision;

    /// <inheritdoc cref="NumCarrier.FractionPrecision"/>
    public int FractionPrecision => Carrier.FractionPrecision;

    /// <summary>An SDIDI VALUE whose precision only the run time knows: one with no compile-time <see cref="Precision"/>, such as a NUMVAL value, a power formed on the SDIDI or
    /// a function's result, and every operation over one. Its precision is not its placeholder scale 0: giving it 0 would make
    /// `IF FUNCTION NUMVAL ("0.000000000000001") / 2 > 0` truncate the quotient at 14 places, to zero.
    /// <see cref="FractionPrecision"/> refuses it; a nested quotient reads it through <see cref="WithPrecision"/>.</summary>
    public bool RuntimePrecision => Carrier is SdidiCarrier { Precision: null };

    /// <summary>The value read from the local <paramref name="hold"/> keeps its node in. One carried with its operands' precision (<see cref="WithPrecision"/>) is kept as that pair.</summary>
    public NumX Held(EmitBuilder b, Func<EmitExpr, EmitExpr> hold)
    {
        if (WithPrecision is not { } pair) return this with { Node = hold(NumValue.Held(b, this)) };
        var both = hold(pair);
        var kernels = NumNodes.Shared;
        using var scope = kernels.B.Family(EmitFamily.NumericExpressions);   // the caller's scope is of its own builder
        return this with { Node = kernels.DecWithPrecisionValue(both), WithPrecision = both };
    }
}

/// <summary>Small text utilities shared by every backend emitter: loud-failure guards, literal escaping, and the
/// numeric-literal → unscaled-<c>long</c> conversions.</summary>
internal static class EmitText
{
    /// <summary>A statement that fails loud at run time for an unsupported construct: <c>NotImplemented.Run(feature)</c>.</summary>
    public static Tree.ExprStmt LoudStmt(Tree.EmitBuilder b, string feature) =>
        b.Do(b.Call(Tree.RuntimeRefs.NotImplemented.Run, null, b.Constant(new Tree.PrimitiveType(Tree.Primitive.String), feature)));

    /// <summary>The character value of a figurative <c>ALL literal-1</c> in a WIDTH-SPECIFIED context (a VALUE clause /
    /// a fixed-length receiver / a compared-with operand; ISO §2023:8.3.3.6.4 GR2): the literal is repeated character by
    /// character until its length is ≥ <paramref name="width"/>, then truncated from the right to <paramref
    /// name="width"/> (or 1, whichever is greater). An empty literal yields spaces. (A length-UNSPECIFIED context,
    /// DISPLAY / STOP / STRING, uses the literal once per GR3c, NOT this.)
    /// <para>The rule itself lives in the runtime (<c>CobolString.FigToWidth</c>), a relation
    /// condition sizes the same figurative at runtime (the associated operand may be a reference-modified or
    /// function-result item whose character-position count is not a compile-time property), and the constant fold
    /// must not be a second copy of GR2 that can drift from it: the fold calls it at compile time.</para></summary>
    public static string RepeatToWidth(string literal, int width) => WiseOwl.Cobol.Runtime.Values.Text.CobolString.FigToWidth(literal, width);

    // The ALL literal-1 form (ISO §2023:8.3.3.6.2 Format 6 / §2023:8.3.3.6.4 GR9) is not forwarded from here: every
    // reader of a VALUE / level-88 operand asks FigurativeConstants.Classify, which parts Formats 1-5
    // from Format 6 in one place and delegates the Format-6 half to CobolLiteral.AllLiteralRaw.
    // A forwarding method here would be a second name for the rule.

    /// <summary>Render a numeric literal as a scaled integer: its digits as the unscaled value, its fractional
    /// digit count as the scale (e.g. <c>"3.5"</c> → <c>(35L, 1)</c>, <c>"-12"</c> → <c>(-12L, 0)</c>). A literal
    /// wider than 18 digits (legal to 31, ISO §2023:8.3.3.3.2, the 2002+ wide tier) emits an <c>Int128.Parse</c>
    /// since C# has no Int128 literal form.
    /// <para>A floating-point literal is a scaled integer too (<c>NumericLiteral.TryUnscaledParts</c>, ISO §2023:8.3.3.3.3
    /// rule 5) and this helper's contract is that pair. The literal's own source text as a
    /// binary64 <c>Real</c> NumX is not a scaled integer at all, and the two consumers that render an
    /// operand through this helper (the CALL argument lane and the INVOKE argument lane) would then hand a C#
    /// <c>double</c> to a <c>ManagedPointer&lt;long|Int128&gt;.Cell(…)</c>: the generated C# would not compile, so
    /// conforming source would be rejected by a raw Roslyn CS1503 with no COBOL diagnostic at all.</para>
    /// <para>It is the arithmetic lane too: <c>NumericRenderer.LiteralNum</c> is this rendering, except for a floating-point literal whose
    /// exponent places it past the <c>Int128</c> lane. Only a literal that is not canonical at all (which the binder has already
    /// diagnosed) falls through to the <c>Real</c> form.</para></summary>
    public static NumX UnscaledLit(string text)
    {
        var k = NumNodes.Shared;
        using var scope = k.B.Family(EmitFamily.NumericExpressions);
        if (!WiseOwl.Cobol.Frontend.Common.NumericLiteral.TryUnscaledParts(text, out string digits, out int scale))
            // a floating-point literal's own text is a binary64 constant (the literal the source wrote, read exactly as C# reads it)
            return new NumX(k.B.Constant(new PrimitiveType(Primitive.Double), double.Parse(text.Trim().TrimStart('+'), System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture)), new Binary64Carrier());
        var literal = k.IntLiteral(digits, out bool u);
        return new NumX(literal, NumCarrier.OfScaled(scale, unsignedWide: u, WiseOwl.Cobol.Frontend.Common.NumericLiteral.UnscaledDigitBound(digits)));
    }

    /// <summary>The one carrier decision for an unscaled integer literal: the rendered C# text, the
    /// unsigned-wide flag, and the C# carrier type that text is typed as, decided together so they cannot
    /// disagree. The CALL / INVOKE argument lanes need the third fact: a <c>CobolArg</c>'s cell is a
    /// <c>ManagedPointer&lt;T&gt;</c> and <c>T</c> has to be the type the rendered expression actually has.
    /// <para>The cell type is not re-derived at the call site from a SOURCE-TEXT digit
    /// count: that counts a floating-point literal's exponent digits as significand digits, <c>1.5E+3</c>
    /// "has 3 digits", so the site would ask for a <c>long</c> cell and hand it a <c>double</c> expression. Two
    /// derivations of one fact disagree. Deriving the carrier here, from the same magnitude test that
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

    /// <summary>The signed digit string of a numeric literal's unscaled value at <paramref name="scale"/> fractional digits, the
    /// value a node states as a constant: e.g. <c>"3.5"</c> at scale 2 → <c>350</c>, <c>"12"</c> at scale 0 →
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
