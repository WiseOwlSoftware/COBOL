// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// ── Numeric expressions (scale-tracked at render time by the backend) ──────────────────────────────────────────

/// <summary>A bound numeric expression: a tree of resolved operands and operators (no parse context).</summary>
[BoundNode]
public closed record BoundExpr
{
    /// <summary>The ARITHMETIC in force for the operation this expression is: under ARITHMETIC IS
    /// STANDARD, set on the root of an arithmetic expression or numeric or integer function that is an operation of its own
    /// (<c>NativeArithmeticOperations.IsOwnOperation</c>): true when one of its own operands has a usage of binary-char …
    /// float-extended (§2002:8.8.1.3), false when none has. Null otherwise: a nested expression is evaluated by the operation
    /// that covers it, and an expression of another arithmetic by what is in force. The binder bound it under the same
    /// decision (<c>BinderContext.OperationArithmetic</c>); the numeric and intrinsic renderers push it, so a statement whose
    /// operations disagree evaluates each by its own arithmetic.</summary>
    public bool? NativeArithmeticOperation { get; init; }

    /// <summary>Where the source writes it (<c>WrittenPositions</c>); unset for a node the compiler made.</summary>
    public WrittenAt WrittenAt { get; init; }
}

/// <summary>A numeric literal, kept as raw source text (e.g. <c>"3.5"</c>, <c>"-12"</c>); the backend scales it.
/// <paramref name="Carrier"/> is set only where the value is a binary floating-point carrier value that the text
/// merely images: the §2023:15.43 / §2023:15.58 / §2023:15.83 fold of a binary32 or binary64 usage's extreme.
/// The text is then the shortest decimal that rounds to that value, the image a DISPLAY of the item shows, and is not the value:
/// the greatest binary32 is 340282346638528859811704183484516925440, which <c>3.4028235E+38</c> is above, and the greatest binary64
/// has 309 digits. §2023:15.43.4 RV2 returns the value "that may be represented in argument-1", so the backend evaluates such a
/// literal as an item holding that value is evaluated (<c>NumericRenderer.CarrierLiteral</c>), in every position, and reads the text
/// only for its characters.</summary>
public sealed record BoundNumLiteral(string Text, BinaryFloatCarrier? Carrier = null) : BoundExpr
{
    /// <summary>True when this literal is a function-identifier's value folded at bind time (a LENGTH of a fixed item,
    /// an algebraic extreme, a constant function) rather than a literal the source wrote. The fold keeps its origin
    /// because every syntax rule that asks "is this operand a literal?" is about the operand as written: a
    /// function-identifier references "the unique data item that results from the evaluation of a function"
    /// (§2023:8.4.3.2.1), never a literal, whatever the compiler can compute of its value. Set once, where every bound
    /// function result passes (<c>IntrinsicBinder.BindIntrinsicCore</c>), and carried to the operand by
    /// <c>IntrinsicBinder.OperandOf</c>.</summary>
    public bool FunctionValue { get; init; }

    /// <summary>True when the source wrote the figurative constant ZERO as the arithmetic operand (§2023:8.8.1.1), set by its one
    /// reading (<c>ArithmeticOperandScreen.ZeroOperand</c>). Enclosed in parentheses it is a boolean expression too
    /// (§2023:8.8.2), which the literal 0 is not: <c>RelationConditionBinder.CheckedRelational</c> asks it.</summary>
    public bool FigurativeZero { get; init; }

    /// <summary>The §2023:15.2 type of the folded function, set where the fold is made (<c>IntrinsicCallTail.Folded</c>);
    /// null for a literal the source wrote. The folded TEXT does not carry the type: HIGHEST-ALGEBRAIC of a PIC ZZ9
    /// item folds to <c>999</c> and is a NUMERIC function (§2023:15.43.1), which §2023:8.4.3.2.3 SR11 refuses where an integer
    /// is required "even though a particular reference … might yield an integer value".</summary>
    public IntrinsicType? FunctionType { get; init; }

    /// <summary>The folded function (LENGTH, HIGHEST-ALGEBRAIC …), set where the fold is made
    /// (<c>IntrinsicCallTail.Folded</c>); null for a literal the source wrote. DISPLAY's device form asks it: a fold GnuCOBOL
    /// makes too (<see cref="FunctionDeviceForm.Literal"/>) shows as the literal it is, and any other folded value shows as the
    /// returned value of the call it replaced.</summary>
    public IntrinsicFunction? FoldedFunction { get; init; }

    /// <summary>The decimal separator the source wrote the literal with, see
    /// <see cref="BoundNumericLiteral.DecimalSeparator"/>, to which <c>IntrinsicBinder.OperandOf</c> carries it.</summary>
    public char DecimalSeparator { get; init; } = '.';

    /// <summary>The operand this literal is - the one mapping from a bound literal expression to its operand
    /// (<c>IntrinsicBinder.OperandOf</c>, <see cref="BoundComputedOperand.EnclosedOperand"/>): a folded function keeps saying so, and its
    /// type, and the source's decimal separator travels.</summary>
    public BoundNumericLiteral AsOperand() =>
        new(Text) { Carrier = Carrier, FunctionValue = FunctionValue, FunctionType = FunctionType, FoldedFunction = FoldedFunction, DecimalSeparator = DecimalSeparator };
}

/// <summary>The ISO/IEC 60559 binary interchange format a <see cref="BoundNumLiteral"/>'s value is exactly a value
/// of (binary32: COMP-1 / FLOAT-SHORT / FLOAT-BINARY-32; binary64: the other binary float usages).</summary>
public enum BinaryFloatCarrier { Binary32, Binary64 }

/// <summary>A reference to a numeric data item.</summary>
public sealed record BoundNumRef(Place Place) : BoundExpr
{
    /// <summary>The operand this reference is - the one mapping from a bound item reference to its operand
    /// (<c>IntrinsicBinder.OperandOf</c>, <see cref="BoundComputedOperand.EnclosedOperand"/>).</summary>
    public BoundFieldOperand AsOperand() => new(Place);
}

/// <summary>A binary arithmetic node (<c>+ - * /</c>).</summary>
public sealed record BoundBinary(BoundExpr Left, char Op, BoundExpr Right) : BoundExpr;

/// <summary>Arithmetic negation.</summary>
public sealed record BoundNegate(BoundExpr Operand) : BoundExpr;

/// <summary>Exponentiation (<c>base ** exp</c>). <see cref="NegativeBaseRealRoots"/>: the COBOL-85 rule for a negative base is in
/// force, §1985:VI.6.2.3 GR5c's size error only when no real number is the result, rather than the integer-exponent rule of
/// §2023:8.8.1.2 GR6c (<c>DialectBehavior.NegativeBaseRequiresIntegerExponent</c>).</summary>
public sealed record BoundPower(BoundExpr Base, BoundExpr Exp, bool NegativeBaseRealRoots) : BoundExpr;

/// <summary>An INDEXED BY index-name read as its 1-based occurrence number.
/// Valid in SET senders, SEARCH, relation conditions, and subscripts (ISO §2023:13.18.38).</summary>
/// <param name="Index">The declaration the reference identifies; null for a reference whose resolution failed: the error is reported,
/// and the node keeps the index-name shape for the screens that follow.</param>
public sealed record BoundIndexRef(IndexDeclaration? Index) : BoundExpr;

/// <summary>The LINAGE-COUNTER special register of <paramref name="File"/> (ISO §2023:8.4.3.14): a read-only unsigned
/// integer the I-O control system alone modifies (§2023:13.18.34.4 GR7b), the current line within the page body. It is
/// runtime-sourced (the file connector's counter, since a register belongs to the subsystem that maintains it), never a
/// synthesized storage item; SR2 bars it from receiving positions (receiving resolution fails loud).</summary>
public sealed record BoundLinageCounterRef(FileModel File) : BoundExpr;

/// <summary>A report's LINE-COUNTER or PAGE-COUNTER register (ISO §2023:8.4.3.15): an unsigned integer the Report
/// Writer Control System alone maintains (GR1-GR4), runtime-sourced from the report's engine instance (as
/// <see cref="BoundLinageCounterRef"/> is from its file connector), never a storage
/// item. SR3 bars LINE-COUNTER from receiving positions (receiving resolution rejects at bind).</summary>
public sealed record BoundReportCounterRef(ReportModel Report, bool IsPage, int Depth = 0) : BoundExpr
{
}

// A report sum counter has no register node of its own: it is read through the ordinary identifier machinery, as
// `Model.ReportSumCounterPlace`. That gives it one identity (the entry's ordinal, §2023:13.18.54.4 GR1; a data-name
// would not do, since two entries may legally share one), one accessor, and a receiving side, which §2023:13.18.54.4
// GR12 ("It is permissible for procedure division statements to alter the content of sum counters") needs and a
// read-only BoundExpr could not have.

/// <summary>A report VARYING counter read (ISO §2023:13.18.64.4 GR3/GR4, the per-repetition counter persists
/// through its occurrence and acts as a source item): a scale-0 integer, <paramref name="Counter"/> the compose-local
/// counter by its identity (<see cref="MethodLocal"/>), which the backend names where it declares it.
/// Produced only by the report-section compose emission (a counter is referable only within its entry, §2023:13.18.64.3
/// SR2).</summary>
public sealed record BoundVaryingCounterRef(MethodLocal Counter) : BoundExpr;

/// <summary>The value of one position of the place model (<see cref="Position"/>: a subscript's occurrence number, a cell table's component
/// ordinal, a window's byte offset), as the place's own access evaluates it: a scale-0 integer. The VALIDATE statement compares a condition's
/// reference with the occurrence of a table identifier-1 names through it (<see cref="StorageExtent.WithinAtRunTime"/>), so a reference to an
/// occurrence inside the operand reads the default value established for it and one outside reads the content (§2023:13.18.17.4 GR1).</summary>
public sealed record BoundPositionRead(Position Value) : BoundExpr;

/// <summary>An OCCURS DEPENDING table's CURRENT extent (ISO §2023:13.18.38.4 GR8, "the rules of the OCCURS clause for a
/// sending data item", which §2023:15.50.4 RV4b / §2023:15.14.4 RV2b invoke): <paramref name="FixedWidth"/> plus
/// data-name-1's value × <paramref name="ElemWidth"/>, the value clamped to [<paramref name="MinOccurs"/>,
/// <paramref name="MaxOccurs"/>] with EC-BOUND-ODO set outside them (§2023:13.18.38.4 GR7). A scale-0 integer,
/// runtime-sourced from <paramref name="Depending"/> (data-name-1's place). Produced only by the LENGTH /
/// BYTE-LENGTH variable-length-group builder; the backend renders <c>CobolTable.OdoExtent</c>: the same helper
/// the group's sending image slices with, so the two extents cannot disagree. The widths are in the group's own
/// position unit: characters, or, in a group holding USAGE BIT items (§2023:8.5.1.6.3), BIT positions,
/// with <paramref name="PositionsPerCharacter"/> positions to a character (8) so the extent rounds up to whole
/// characters (<c>CobolTable.OdoExtentChars</c>, the image channel's rounding), or 1 when the positions are the
/// answer (a bit group's LENGTH in boolean positions, §2023:15.50.4 RV1). <paramref name="TrailingWidth"/> is the padding of
/// the table's LAST occurrence that its <paramref name="ElemWidth"/> stride counts and its extent does not (a bit table's
/// with an ALIGNED subject or member, §2023:13.18.1.4 GR2; <c>BitLayout.TrailingFillerBits</c>): given back once an occurrence exists, so the
/// answer is the one the same table fixed at that many occurrences has.</summary>
public sealed record BoundOdoExtent(Place Depending, int MinOccurs, int MaxOccurs, int FixedWidth, int ElemWidth,
    int TrailingWidth, int PositionsPerCharacter = 1) : BoundExpr
{
    /// <summary>The BASED entry's data-address field (<c>__addr_X</c>) when the group is a BASED record whose data-name-1 is
    /// inside it: §2023:15.50.4 RV4a / §2023:15.14.4 RV2a, "if argument-1 is a based entry not associated with actual data … the
    /// length of argument-1 is determined in accordance with the rules of the OCCURS clause for a receiving data item", which for
    /// data-name-1 inside the group is §2023:13.18.38.4 GR8b's maximum; only an associated entry reads data-name-1 (r4b). A
    /// data-name-1 outside the group reads its value either way (GR8a), so it carries none. The renderer tests the pointer for null
    /// before anything under the entry is dereferenced (a null data address traps in <c>CobolPtr.Deref</c>).</summary>
    public string? BasedAddress { get; init; }
}

/// <summary>An operand the binder could not give a meaning to: the backend emits a loud runtime guard.
/// The wrong use cannot be written: the constructor is private, and the node is obtainable
/// only as a <see cref="BoundFailure.Refused"/> (the SOURCE is wrong and the site reported the rule, the one statement funnel
/// fails the compile with COBOL2362 if the statement drew no error) or as an <see cref="BoundFailure.Unbuilt"/> shape
/// (Wise Owl COBOL's gap, announced by that funnel as COBOL1756). Either way it can never compile silently into a
/// run-time abort.</summary>
public sealed record BoundExprError : BoundExpr, IBoundErrorNode<BoundExprError>
{
    /// <summary>The failure this node carries (<see cref="BoundFailure"/>).</summary>
    public BoundFailure Failure { get; }

    /// <summary>What could not be bound: the text of the run-time guard.</summary>
    public string Feature => Failure.Feature;

    /// <summary>True for a shape Wise Owl COBOL has not built; false for a refusal of the source.</summary>
    public bool IsUnbuilt => Failure.IsUnbuilt;

    private BoundExprError(BoundFailure failure) { Failure = failure; }

    static BoundExprError IBoundErrorNode<BoundExprError>.Of(BoundFailure failure) => new(failure);
}

/// <summary>The expression twin of <see cref="BoundPerEvaluation"/>: an operand carrying the evaluation
/// <paramref name="Steps"/> its <paramref name="Inner"/> expression consumes, for an operand window the
/// statement evaluates repeatedly: each activation runs once per evaluation of that window, not once per
/// statement (ISO §2023:8.4.3.2.4 GR1/GR6a "the value … is determined when the function is referenced at runtime";
/// §2023:8.8.4.13 GR2). The windows that produce it today are §2023:14.9.28.4 GR12's: "Item identification for
/// identifier-3, identifier-4, identifier-6, identifier-7, index-name-2, and index-name-4 is done each time the
/// content … is used in a setting or augmenting operation", a PERFORM VARYING BY operand (per augment) and an
/// AFTER level's FROM operand (per outer-augment re-initialization).
/// <para>The consumer emits the activations as statements, it does not render an IIFE. <see cref="BoundPerEvaluation"/>
/// must be an immediately-invoked <c>Func&lt;bool&gt;</c> because a condition sits in a C# loop header where no
/// statement can precede it per iteration; the set/augment windows ARE statement positions, so the consumer
/// (<c>ControlFlowEmitter.RenderPerEvaluation</c>) emits each activation through the one statement emitter
/// immediately before the operation that reads the value: once per operation. Either way every step is an
/// <see cref="BoundStatement.OperandEvaluation"/>, and a RESUME for a condition it raises or propagates leaves
/// through the carrying statement's <see cref="BoundActivationSite"/>.</para>
/// <para>Like its condition twin, <paramref name="Steps"/> is <see cref="BoundStatement"/> so it carries
/// every pending pre-op kind: a user-function activation, a §2023:15.4 function-bearing-subscript temporary
/// store and the GET of an object property. A rendering site that does not own the window fails loud rather than dropping the
/// activations (<c>NumericRenderer.Visit</c>).</para></summary>
public sealed record BoundPerEvaluationExpr(IReadOnlyList<BoundStatement> Steps, BoundExpr Inner) : BoundExpr;

/// <summary>A resolved intrinsic-function call (ISO §15): the catalog row (already
/// category-resolved for the polymorphic MAX/MIN families) plus the typed bound arguments, table(ALL) expanded,
/// the §2023:15.68.3 AR3 default currency injected, never a pre-rendered C# fragment. <paramref name="Args"/> are
/// <see cref="BoundOperand"/>s, not <see cref="BoundExpr"/>s: the string-argument functions (NUMVAL, ORD,
/// LOWER-CASE …) take alphanumeric operands the expression tree cannot represent; numeric argument expressions
/// wrap as <see cref="BoundComputedOperand"/>. <paramref name="Collate"/> marks a CHAR/ORD call bound under a non-identity PROGRAM COLLATING
/// SEQUENCE (§2023:15.15.4 RV2 / §2023:15.70.4): the backend then passes its collating-weights table; when false that
/// table's field does not even exist in the generated code.</summary>
public sealed record BoundIntrinsicCall(
    IntrinsicSig Sig, IReadOnlyList<BoundOperand> Args, PicCategory ResultCategory, bool Collate = false) : BoundExpr
{
    /// <summary>Whether an evaluation of the function changes the value of the next one: RANDOM's "next number in the current sequence" (§2023:15.75.3 AR5). A
    /// statement that has more than one use for its value evaluates it once.</summary>
    public bool HasEffect => Sig.Id is IntrinsicFunction.Random;

    /// <summary>The call's §2023:15.2 type, decided once (from the arguments as written) when the call is bound. Every reader
    /// asks this (the Integer-position screens, <c>IsIntegerOperand</c>, the value lane), and none
    /// re-derives it from <see cref="Args"/>: <c>OperandOrder.Window.Settle</c> swaps a frozen argument for the
    /// compiler temporary that holds its value (§2023:8.4.3.2.4 GR2), and an arithmetic expression held in a scale-0
    /// temporary is an integer data item where the expression it replaced was not, so a type re-read from the swapped
    /// <see cref="Args"/> would make one call Integer or Numeric according to whether a later argument activated a user-defined
    /// function. The <c>with</c> that settles a call copies this property, so the type stays the one the arguments as written
    /// gave (§15.x.1's result-type tables). It is decided when <see cref="Arithmetic"/> is set, because whether an argument
    /// expression is an integer depends on the arithmetic that evaluates it.</summary>
    public IntrinsicType ResultType
    {
        get => _resultType
            ?? throw new InvalidOperationException($"FUNCTION {Sig.Name} was bound without the arithmetic in force, so its type is undecided");
        // The type no reading of the arguments gives: a phrase's (CONVERT's destination format, §2023:15.19.1), or that of a call whose
        // arguments were refused (IntrinsicResultType.KnownWithRefusedArguments).
        internal init => _resultType = value;
    }

    /// <summary>The ARITHMETIC in force for the statement that references the function (§2023:11.9.5, the ARITHMETIC clause).
    /// Required, so no call is bound without it: whether an argument such as <c>B27 / 0.0001 / 16384 * 16384</c> is
    /// always an integer depends on the digits that arithmetic keeps (<see cref="TypeSixClassifier.IsAlwaysIntegral"/>), and the
    /// call's type (MAX of an integer argument is an integer function) is decided from it, once, here.</summary>
    public required ArithmeticMode Arithmetic
    {
        get => _arithmetic;
        init
        {
            _arithmetic = value;
            _resultType ??= IntrinsicResultType.Resolve(Sig, Args, value);
            _carrierFacts ??= IntrinsicResultType.CarrierFacts(Sig, Args, _resultType.Value);
        }
    }

    /// <summary>The catalog facts that decide the call's carrier, decided once with its type: the data the
    /// bound layer's carrier prediction (<see cref="FunctionValueLane"/>) and lane rule (<see cref="NumericLanes.LaneOf(BoundExpr, LaneContext)"/>) read of a call,
    /// from the arguments as written (a frozen argument's temporary keeps them, as it keeps <see cref="ResultType"/>).</summary>
    internal IntrinsicCarrierFacts CarrierFacts => _carrierFacts
        ?? throw new InvalidOperationException($"FUNCTION {Sig.Name} was bound without the arithmetic in force, so its carrier facts are undecided");

    private readonly IntrinsicCarrierFacts? _carrierFacts;

    private readonly ArithmeticMode _arithmetic;
    private readonly IntrinsicType? _resultType;

    /// <summary>CHAR-NATIONAL / ORD-over-a-national-argument bound under a non-native NATIONAL program collating
    /// sequence (an <c>ALPHABET … FOR NATIONAL</c> literal phrase; §2023:15.16.4 / §2023:15.70.4 RV2): the backend then
    /// passes the emitted <c>__COLLATE_NAT</c> table; when false the field does not even exist.
    /// Never true together with <see cref="Collate"/>: each call reads exactly one class's sequence.</summary>
    public bool CollateNat { get; init; }

    /// <summary>CHAR bound under an identity alphanumeric program collating sequence over fewer characters than the native set
    /// (STANDARD-1 / STANDARD-2 or the ASCII code-name: <see cref="AlphabetDef.BoundedIdentityPositions"/>): the number of
    /// positions in that sequence, which bounds argument-1 (§2002:15.13.2 AR2, §2023:15.15.3 AR2). Null for every other
    /// call, CHAR under the native order or a carrier (<see cref="Collate"/>, whose own count bounds it) included.</summary>
    public int? CharPositions { get; init; }

    /// <summary>MAX, MIN, ORD-MAX or ORD-MIN whose arguments are compared as strings: every argument is alphanumeric,
    /// national or class-neutral and at least one is not neutral, so the class all arguments share (§2023:15.59.3 AR2: "All arguments
    /// shall be of the same class") is a string class, and the comparisons "are made according to the rules for simple conditions"
    /// (§2023:15.59.4 RV1) between strings, by the program collating sequence (<see cref="Collate"/> / <see cref="CollateNat"/>). ORD-MAX
    /// and ORD-MIN still return an ordinal ("The type of this function is integer", §2023:15.71.1), so this is a fact about the
    /// comparison and not the type. The binder decides it once (<c>IntrinsicBinder</c>); false for every other call.</summary>
    public bool ComparesStrings { get; init; }

    /// <summary>DATE-OF-INTEGER, DAY-OF-INTEGER, INTEGER-OF-DATE or INTEGER-OF-DAY bound for an edition whose integer date form has
    /// no upper bound: the 1989 intrinsic function module, where the year is bounded below only (§1989:A.2.16.3 AR1;
    /// <c>DialectBehavior.IntegerDateFormBounded</c> inactive). False for every other call.</summary>
    public bool IntegerDateFormUnbounded { get; init; }

    /// <summary>NUMVAL-C bound for an edition that puts no rule on the CONTENT of argument-2: the 1989 intrinsic function module
    /// asks only its class (§1989:A.2.30.3 AR4; <c>DialectBehavior.NumvalCCurrencyContentRules</c> inactive),
    /// so the run-time body scans for the currency string as written. False for every other call.</summary>
    public bool CurrencyContentUnrestricted { get; init; }

    /// <summary>A reference modification applied to this function's result: <c>FUNCTION CURRENT-DATE (1:4)</c>,
    /// <c>FUNCTION UPPER-CASE("abc") (1:2)</c>, and their keyword-omitted twins. ISO §2023:8.4.3.1.2
    /// Format 3 composes an identifier from an identifier plus a reference-modifier, and §2023:8.4.3.3.3 SR2 admits a
    /// function-identifier as identifier-1; §2023:8.4.3.1.4 GR1 (f)→(g) fixes the order: the argument list binds to
    /// the name first, then the reference modifier applies to the identifier on its left.
    /// <para>It is a property of this node, not a wrapper around it, and that is a deliberate structural choice. The
    /// alphanumeric string channel is selected by pattern-matching <c>BoundComputedOperand { Expr:
    /// BoundIntrinsicCall }</c> (<c>OperandCharacters.AsString</c>, for one); a wrapper node would
    /// silently stop matching there, and the failure would not be a compile error but a dropped reference modification,
    /// a silent wrong answer. The property also keeps <see cref="ResultCategory"/> correct with no
    /// extra rule: §2023:8.4.3.3.4 GR6 preserves class and category for the three categories SR2 admits (alphanumeric,
    /// boolean, national), so a ref-modified result has the same category as the unmodified one.</para>
    /// <para>Null for every unmodified call, which is nearly all of them. SR2 confines this to alphanumeric /
    /// boolean / national functions (all of which render through the one <c>IntrinsicRenderer.RenderStringNode</c>)
    /// so exactly one emit site has to honour it, and a numeric-result call can never carry one.</para></summary>
    public RefModSpec? RefMod { get; init; }

    /// <summary>EXCEPTION-FILE / EXCEPTION-FILE-N with a file-connector-name argument (§2023:15.28.4 RV2 / §2023:15.29.4 RV2,
    /// COBOL-2023): the resolved FD <see cref="FileModel"/> the function reports the I-O status of. Non-null only
    /// for the arg form; the renderer passes that file's connector key so the runtime reads the named connector's
    /// status (not the last exception's). Null for the no-argument form and every other function.</summary>
    public FileModel? FileArg { get; init; }

    /// <summary>TRIM (§2023:15.96.4): 0 = both leading and trailing (rule 3), 1 = LEADING (rule 1), 2 = TRAILING
    /// (rule 2), the LEADING/TRAILING phrase keyword, extracted at bind time. Zero for every other function.</summary>
    public int TrimMode { get; init; }

    /// <summary>STANDARD-COMPARE (§2023:15.85.2's optional <c>ordering-name-1</c>): the decoded literal-9 of the
    /// SPECIAL-NAMES ORDER TABLE clause the name resolves to (§2023:12.3.7.4 GR17, literal-9 identifies the cultural
    /// ordering table), captured at bind time (<c>StandardCompareBinder</c>) from the declared ordering-name; when no ordering-name was
    /// written, the name of the default ordering table of the edition in force (§2023:15.85.3 AR5). <see langword="null"/> for
    /// every other function.
    /// <para>The NAME is not carried: §2023:12.3.7.3 SR9 confines an ordering-name to this one function, so it
    /// identifies nothing outside the SPECIAL-NAMES paragraph, and a bound node carries complete semantics
    /// (the backend never asks the configuration model anything).</para></summary>
    public string? OrderingTable { get; init; }

    /// <summary>The LOCALE functions (§2023:15.51, §2023:15.54): the optional <c>locale-name-1</c> resolved at
    /// bind to the one <see cref="LocaleRef"/>, <see cref="LocaleRef.Current"/> when no name was written (§2023:14.6.6 GR7/r8:
    /// the locale current for LC_COLLATE / LC_TIME at use, or the one <see cref="HeldLocale"/> holds), the named symbol otherwise (its normalized tag travels
    /// to the runtime; availability is decided at use, EC-LOCALE-MISSING). <see cref="LocaleRef.Current"/> for every
    /// other function.</summary>
    public LocaleRef Locale { get; init; } = LocaleRef.Current;

    /// <summary>The LOCALE category this call reads from the LOCALE item identification identifies (§2023:14.6.4 step 1), or null for a call that
    /// reads none: LC_COLLATE for LOCALE-COMPARE (§2023:14.6.6 GR7), LC_TIME for the LOCALE date and time functions (§2023:14.6.6 GR8;
    /// §2023:15.54.4 RV1), LC_MONETARY for NUMVAL-C and TEST-NUMVAL-C with the LOCALE keyword (§2023:15.68.3 AR5a), each when no locale-name-1 was
    /// written. The one list the binder's hold and the renderer's locale argument ask.
    /// <para>No other function is here, by the text. UPPER-CASE and LOWER-CASE name their locale or use the character classification, which is fixed
    /// at the activation of the runtime element (§2023:14.6.6 GR2), as the ANYCASE keyword's folding does. The functions of the program collating
    /// sequence (MAX, MIN, ORD-MAX, ORD-MIN, ORD, CHAR, CHAR-NATIONAL) compare by "the locale current at the time the collating sequence is used
    /// at runtime" (§2023:12.3.6.4 GR12), a time of its own, as the editing of a LOCALE picture is (§2023:14.6.6 GR6).</para></summary>
#pragma warning disable CS8524 // every member has an arm, and Sig.Id holds no other value
    public LocaleCategory? CurrentLocaleCategory => Locale.Named is not null ? null : Sig.Id switch
    {
        IntrinsicFunction.LocaleCompare => LocaleCategory.Collate,
        IntrinsicFunction.LocaleDate or IntrinsicFunction.LocaleTime or IntrinsicFunction.LocaleTimeFromSeconds => LocaleCategory.Time,
        IntrinsicFunction.NumvalC or IntrinsicFunction.TestNumvalC => LocaleWritten ? LocaleCategory.Monetary : null,
        IntrinsicFunction.Abs or IntrinsicFunction.Acos or IntrinsicFunction.Annuity or IntrinsicFunction.Asin or IntrinsicFunction.Atan
            or IntrinsicFunction.Baseconvert or IntrinsicFunction.BooleanOfInteger or IntrinsicFunction.ByteLength or IntrinsicFunction.Char
            or IntrinsicFunction.CharNational or IntrinsicFunction.CombinedDatetime or IntrinsicFunction.Concat or IntrinsicFunction.Convert
            or IntrinsicFunction.Cos or IntrinsicFunction.CurrentDate or IntrinsicFunction.DateOfInteger or IntrinsicFunction.DateToYyyymmdd
            or IntrinsicFunction.DayOfInteger or IntrinsicFunction.DayToYyyyddd or IntrinsicFunction.DisplayOf or IntrinsicFunction.E
            or IntrinsicFunction.ExceptionFile or IntrinsicFunction.ExceptionFileN or IntrinsicFunction.ExceptionLocation
            or IntrinsicFunction.ExceptionLocationN or IntrinsicFunction.ExceptionStatement or IntrinsicFunction.ExceptionStatus
            or IntrinsicFunction.Exp or IntrinsicFunction.Exp10 or IntrinsicFunction.Factorial or IntrinsicFunction.FindString
            or IntrinsicFunction.FormattedCurrentDate or IntrinsicFunction.FormattedDate or IntrinsicFunction.FormattedDatetime
            or IntrinsicFunction.FormattedTime or IntrinsicFunction.FractionPart or IntrinsicFunction.HighestAlgebraic or IntrinsicFunction.Integer
            or IntrinsicFunction.IntegerOfBoolean or IntrinsicFunction.IntegerOfDate or IntrinsicFunction.IntegerOfDay
            or IntrinsicFunction.IntegerOfFormattedDate or IntrinsicFunction.IntegerPart or IntrinsicFunction.Length or IntrinsicFunction.Log
            or IntrinsicFunction.Log10 or IntrinsicFunction.LowerCase or IntrinsicFunction.LowestAlgebraic or IntrinsicFunction.Max
            or IntrinsicFunction.Mean or IntrinsicFunction.Median or IntrinsicFunction.Midrange or IntrinsicFunction.Min or IntrinsicFunction.Mod
            or IntrinsicFunction.ModuleName or IntrinsicFunction.NationalOf or IntrinsicFunction.Numval or IntrinsicFunction.NumvalF
            or IntrinsicFunction.Ord or IntrinsicFunction.OrdMax or IntrinsicFunction.OrdMin or IntrinsicFunction.Pi
            or IntrinsicFunction.PresentValue or IntrinsicFunction.Random or IntrinsicFunction.Range or IntrinsicFunction.Rem
            or IntrinsicFunction.Reverse or IntrinsicFunction.SecondsFromFormattedTime or IntrinsicFunction.SecondsPastMidnight
            or IntrinsicFunction.Sign or IntrinsicFunction.Sin or IntrinsicFunction.SmallestAlgebraic or IntrinsicFunction.Sqrt
            or IntrinsicFunction.StandardCompare or IntrinsicFunction.StandardDeviation or IntrinsicFunction.Substitute or IntrinsicFunction.Sum
            or IntrinsicFunction.Tan or IntrinsicFunction.TestDateYyyymmdd or IntrinsicFunction.TestDayYyyyddd
            or IntrinsicFunction.TestFormattedDatetime or IntrinsicFunction.TestNumval or IntrinsicFunction.TestNumvalF or IntrinsicFunction.Trim
            or IntrinsicFunction.UpperCase or IntrinsicFunction.Variance or IntrinsicFunction.WhenCompiled or IntrinsicFunction.YearToYyyy => null,
    };
#pragma warning restore CS8524

    /// <summary>A call that reads the current locale (<see cref="CurrentLocaleCategory"/>) and whose arguments activate a function: the data-pointer
    /// temporary into which the statement saved the locale before those arguments were evaluated (a <see cref="BoundSaveLocale"/> registered ahead
    /// of their activations), so the function uses the locale identified for it, not one an argument switched to (§2002:14.5.4; §2023:14.6.4).
    /// Null for every other call.</summary>
    public Place? HeldLocale { get; init; }

    /// <summary>NUMVAL-C / TEST-NUMVAL-C: the LOCALE keyword was written (§2023:15.68.2, <c>argument-1 LOCALE
    /// [locale-name-1]</c>, the §2023:15.68.3 AR5 arm). Needed because <see cref="Locale"/> defaults to
    /// <see cref="LocaleRef.Current"/> on every node, so a bare <c>LOCALE</c> (r5a's current-locale form) and no
    /// phrase at all (the r3/r4 arm, a different accepted language) would reach the renderer identically. The case functions dodge this only because their phrase requires a name.</summary>
    public bool LocaleWritten { get; init; }

    /// <summary>FIND-STRING (§2023:15.37.2): the <c>LAST</c> phrase keyword, seek the last occurrence of argument-2
    /// (rule 1) rather than the first. False for every other function.</summary>
    public bool FindLast { get; init; }

    /// <summary>The ANYCASE phrase was present, FIND-STRING's case-folded search (§2023:15.37.4 RV4: case-insensitive
    /// matching, as if both arguments were lowered per LOWER-CASE) and the NUMVAL-C / TEST-NUMVAL-C case-folded
    /// currency match (§2023:15.68.3 AR4f) share the one flag. False for every other function.</summary>
    public bool Anycase { get; init; }

    /// <summary>SUBSTITUTE (§2023:15.87.2): one mode flag per (argument-2, argument-3) pair, bit 0 = FIRST (rule 3.a),
    /// bit 1 = LAST (rule 3.b), bit 2 = ANYCASE (rule 5); 0 = replace ALL occurrences. <see cref="Args"/> holds
    /// [argument-1, from₁, to₁, from₂, to₂, …]; this list has one entry per pair. Null for every other function.
    /// <para>When <see cref="SubstituteFlat"/> is set (a table(ALL) argument, §2023:15.3),
    /// the pairing is a run-time fact: <see cref="Args"/> holds [part₀, part₁, …] where a part is a written
    /// operand or a table(ALL) enumeration and the first element of all is argument-1, and this list has one flag per
    /// part, the keywords preceding it, which attach to the pair the part's FIRST element starts (a written operand is
    /// its own first element; no keyword precedes argument-1, so part₀'s flag is 0).</para></summary>
    public IReadOnlyList<int>? SubstituteModes { get; init; }

    /// <summary>SUBSTITUTE with a table(ALL) argument in any position: argument-1 and the argument-2 / argument-3 pairs are formed at run
    /// time from the enumerated elements (<c>TextFunctions.SubstituteFlat</c>); see <see cref="SubstituteModes"/>.</summary>
    public bool SubstituteFlat { get; init; }

    /// <summary>FUNCTION LENGTH measured in BYTES over the argument's storage image: §2023:15.50.4 RV6
    /// gives a DYNAMIC LENGTH elementary item its "current length … in bytes" (for a national item 2 × its
    /// character positions) where every other LENGTH runtime shape is a character-position count over the string
    /// image. The renderer's Length arm reads the storage channel when this is set.</summary>
    public bool LengthInBytes { get; init; }

    /// <summary>FUNCTION LENGTH / BYTE-LENGTH of an item whose description fixes the length: that length, when the argument has a subscript to test at run time. The argument is identified
    /// (§2023:14.6.4: "Unless otherwise specified, item identification is done for an identifier as the first step in the evaluation of that identifier") and its content is
    /// not read. Null for every other call.</summary>
    public int? DescribedLength { get; init; }

    /// <summary>FUNCTION LENGTH / BYTE-LENGTH of a variable-length group, measured over its current-extent image:
    /// §2023:15.50.4 RV7 / §2023:15.14.4 RV6 sum the group's fixed parts and every variable-length
    /// member's current length, which for a table of variable-length elements under OCCURS DEPENDING or dynamic
    /// capacity is a per-occurrence loop over run-time storage that the binder's term-by-term sum
    /// (<c>LengthBinder.VariableLengthGroupSum</c>) cannot write down. The group's own <c>CurrentImage</c> IS that
    /// sum by construction (A.1 item 57: <c>LENGTH(G)</c> equals the displayed width), so the renderer takes its
    /// length, the image is in storage characters, which are bytes.</summary>
    public bool OverCurrentImage { get; init; }

    /// <summary>CONCAT (§2023:15.18.4 RV3): the returned value is ALPHABETIC, argument-1 is usage display and every
    /// argument is class alphabetic (a PIC A item, or a nested CONCAT carrying this same rider). The result
    /// category stays <see cref="PicCategory.Alphanumeric"/>, the deliberate PIC A fold (PicInfo) is not
    /// reopened, because this is per-call derived state, not a declarable category, and no §2023:15.3 argument rule
    /// admits class alphabetic, so the rider carries Table 16's finer row to its one consumer
    /// (<c>Table16Operand</c>, through its IsAlphabetic axis). False for every other function.</summary>
    public bool ResultIsAlphabetic { get; init; }

    /// <summary>BASECONVERT (§2023:15.12.3 AR1): argument-1 is "an unsigned integer data item or literal"
    /// (<c>IntegerArgumentRules.UnsignedIntegerItemOrLiteralViolation</c>), which the rule requires when the base in
    /// argument-2 is less than 11. A literal base is screened at bind; under a data-item base the run time raises
    /// EC-ARGUMENT-FUNCTION when this is false and the base's value is below 11. False for every other function.</summary>
    public bool BaseConvertIntegerSource { get; init; }

    /// <summary>CONVERT (§2023:15.19.2) source-format: 0 = ANY, 1 = ANUM/ALPHANUMERIC, 2 = HEX, 3 = NAT/NATIONAL.
    /// Zero for every other function (== ANY, unused there).</summary>
    public int ConvertSource { get; init; }

    /// <summary>CONVERT (§2023:15.19.2) destination base-format: 1 = ANUM, 3 = NAT, 4 = BYTE. Zero for every other
    /// function.</summary>
    public int ConvertDest { get; init; }

    /// <summary>CONVERT (§2023:15.19.2): the HEX destination modifier (§2023:15.19.4 RV2/r4). False for every other function.</summary>
    public bool ConvertDestHex { get; init; }

    /// <summary>MODULE-NAME (§2023:15.65.2): the keyword argument, the runtime's own type. Null for every other
    /// function.</summary>
    public ModuleNameKeyword? ModuleNameKeyword { get; init; }

    /// <summary>WHEN-COMPILED: the text of the compilation's timestamp the call gives, its own form unless a nonstandard function reads it
    /// (<see cref="VendorFunction"/>: MODULE-DATE, MODULE-TIME, MODULE-FORMATTED-DATE).</summary>
    public CompileStampForm StampForm { get; init; }

    /// <summary>MODULE-SOURCE (<see cref="VendorFunction.ModuleSource"/>): the source file of the program, a constant of the compilation, which the call
    /// gives in place of the timestamp. Null for every other function.</summary>
    public string? SourceFile { get; init; }
}

/// <summary>A form of the moment a compilation unit was compiled.</summary>
public enum CompileStampForm
{
    /// <summary>The 21 characters of FUNCTION WHEN-COMPILED (§2023:15.99.3).</summary>
    WhenCompiled,

    /// <summary><c>YYYYMMDD</c>.</summary>
    Date,

    /// <summary><c>HHMMSS</c>.</summary>
    Time,

    /// <summary><c>Mmm dd yyyy hh:mm:ss</c>, the month in English and the day of the month in two positions, without a leading zero.</summary>
    Readable,
}
