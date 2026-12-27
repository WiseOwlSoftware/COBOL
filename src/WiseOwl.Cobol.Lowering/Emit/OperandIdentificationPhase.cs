// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// What an arithmetic statement with a size error phrase evaluates while it identifies its operands. "Any exception condition, including EC-SIZE, that is raised during
/// item identification for the operands … is processed as defined for that exception condition and execution of the arithmetic statement ceases"; the phrase takes a size
/// error only "other than during item identification" (§2023:14.7.5 p2; §2014:14.7.4 p2; §2002:14.6.4 p2). Identification includes a function's evaluation (§2023:14.6.4
/// step 2), its arguments' arithmetic with it. So each intrinsic function of the statement is evaluated into a local ahead of the statement's size-error try
/// (<see cref="Hold(BoundIntrinsicCall, ReceiverContext, Func{NumX})"/>) after every operand written before it whose evaluation can raise a condition
/// (<see cref="Hold(EmitExpr)"/>, <see cref="OperandUnit.IdentifyWritten"/>), and the steps that identify a receiver inside that try, a subscript's evaluation or an object property's accessors, run while <see cref="Running"/>
/// is set, which the try's catches refuse (docs/conformance/3/D-SIZE-ERROR-IN-IDENTIFICATION.md). The binder's pre-operations (a sending subscript, a user function, an
/// inline invocation) stand ahead of the statement already.
/// <para>What the statement evaluates outside those steps is its operation. One nonfatal condition arises there: EC-DATA-CONVERSION, of the storage image of an operand's own
/// content (docs/conformance DOC-A.1-31). It is no condition of identification, so it does not end the statement (§2023:14.6.13.1.4 3) and 4)): where it is checked
/// (<paramref name="contentCanRaise"/>) the run time's <c>ExceptionEngine.IdentificationEndsStatement</c> stands while the statement identifies and not while it operates
/// (<see cref="Operating"/>).</para>
/// <para>COBOL-85 has no item identification and no such paragraph: its phrase takes every size error (<c>DialectBehavior.SizeErrorPhraseExcludesItemIdentification</c>), and
/// the statement has no phase.</para>
/// </summary>
/// <param name="b">The builder of the statement's nodes.</param>
/// <param name="names">The unit's generated names.</param>
/// <param name="contentCanRaise">EC-DATA-CONVERSION is checked at the statement.</param>
internal sealed class OperandIdentificationPhase(EmitBuilder b, NameAllocator names, bool contentCanRaise)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);

    private readonly List<(Local Local, EmitExpr Value)> _steps = [];
    private readonly Dictionary<(BoundIntrinsicCall Call, ReceiverContext Context), NumX> _values = new(ByReference.Instance);

    /// <summary>The functions evaluated and the operands written before them, each with the local that holds its value, in the order the statement names them.</summary>
    public IReadOnlyList<(Local Local, EmitExpr Value)> Steps => _steps;

    /// <summary>True while a receiver's identification runs; null while no receiver of the statement needed it.</summary>
    public Local? Running { get; private set; }

    /// <summary>The value of <paramref name="call"/> in the context <paramref name="context"/>, evaluated once: <paramref name="render"/>'s node goes into a local and the
    /// statement reads the local. A value carried with its operands' precision (<see cref="NumX.WithPrecision"/>) is held as that pair.</summary>
    public NumX Hold(BoundIntrinsicCall call, ReceiverContext context, Func<NumX> render)
    {
        var key = (call, context);
        if (_values.TryGetValue(key, out var held)) return held;
        return _values[key] = render().Held(b, value => b.Load(b.LocalAt(Hold(value))));
    }

    /// <summary>The local a step evaluates <paramref name="value"/> into, after the steps already stated.</summary>
    public Local Hold(EmitExpr value)
    {
        var local = b.NewLocal(names.Next(NameStems.IntermediateEntry), value.Type);
        _steps.Add((local, value));
        return local;
    }

    /// <summary>What ends the initial identification and starts the statement's operation: nothing where no condition of an operand's content is checked.</summary>
    public ImmutableArray<EmitStmt> Operating => Ends(false);

    /// <summary><paramref name="steps"/>, the statements that identify a receiver, run with <see cref="Running"/> set.</summary>
    public ImmutableArray<EmitStmt> Identifying(ImmutableArray<EmitStmt> steps)
    {
        if (steps.IsEmpty) return steps;
        Running ??= b.NewLocal(names.Next(NameStems.SizeErrorIdentifying), Bool);
        return [Set(true), .. Ends(true), .. steps, .. Ends(false), Set(false)];
    }

    private ImmutableArray<EmitStmt> Ends(bool value) =>
        contentCanRaise ? [b.Do(b.Call(RuntimeRefs.ExceptionEngine.IdentificationEndsStatement.Setter!, RunUnitNodes.Exceptions(b), b.Constant(Bool, value)))] : [];

    private EmitStmt Set(bool value) => b.Do(b.Store(b.LocalAt(Running!), b.Constant(Bool, value)));

    /// <summary>One evaluation per function REFERENCE: two references spelled alike (FUNCTION RANDOM + FUNCTION RANDOM) are two evaluations.</summary>
    private sealed class ByReference : IEqualityComparer<(BoundIntrinsicCall Call, ReceiverContext Context)>
    {
        public static readonly ByReference Instance = new();

        public bool Equals((BoundIntrinsicCall Call, ReceiverContext Context) x, (BoundIntrinsicCall Call, ReceiverContext Context) y) =>
            ReferenceEquals(x.Call, y.Call) && x.Context == y.Context;

        public int GetHashCode((BoundIntrinsicCall Call, ReceiverContext Context) key) => HashCode.Combine(RuntimeHelpers.GetHashCode(key.Call), key.Context);
    }
}
