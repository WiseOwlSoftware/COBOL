// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Runtime.CompilerServices;

using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The argument list of a call as a runtime body takes it: written arguments beside the enumeration of a table(ALL) argument
/// (ISO §2023:15.3), whose elements a caller's own intake renders.</summary>
internal sealed class FunctionArgumentLists(EmitContext ctx)
{
    private static readonly ConditionalWeakTable<BoundIntrinsicCall, Dictionary<BoundOperand, int>> Written = new();

    /// <summary>The 0-based position of the written argument <paramref name="operand"/> of <paramref name="ic"/>, or null for an operand that is none: an element of a table(ALL) argument. A list has no limit of
    /// length and a renderer asks for each of its arguments, so a call's arguments are numbered once.</summary>
    internal static int? PositionOf(BoundIntrinsicCall ic, BoundOperand operand) => Written.GetValue(ic, static call =>
    {
        var positions = new Dictionary<BoundOperand, int>(ReferenceEqualityComparer.Instance);
        for (int i = 0; i < call.Args.Count; i++) positions.TryAdd(call.Args[i], i);
        return positions;
    }).TryGetValue(operand, out int position) ? position : null;

    /// <summary>The C# expression enumerating a table(ALL) argument's elements as a <c>T[]</c>:
    /// <c>IntrinsicArguments.AllArgs</c> over the place's ranges, each a lambda over the index vector, so a nested
    /// dynamic-capacity table's capacity reads the outer occurrence's, with the element rendered by
    /// <paramref name="element"/> from the element operand (its subscripts are the index variable's slots).</summary>
    /// <param name="all">The table(ALL) argument, with the range of each subscript written ALL.</param>
    /// <param name="csType">The type of one array element.</param>
    /// <param name="element">Renders the element operand as <paramref name="csType"/>.</param>
    /// <param name="lead">When given, renders the first enumerated element instead (<c>IntrinsicArguments.AllArgs</c>'s
    /// lead lambda), the table(ALL) is the leading argument and its first element is argument-1.</param>
    internal EmitExpr AllArgsExpr(TableAllPlace all, EmitType csType, Func<BoundOperand, EmitExpr> element,
        Func<BoundOperand, EmitExpr>? lead = null)
    {
        var e = new BoundFieldOperand(all.Element);
        var tree = ctx.RequiredTree(nameof(FunctionArgumentLists));
        return TableAllArgs(tree.Builder, tree.Places, csType, all, () => element(e), lead is null ? null : () => lead(e));
    }

    /// <summary>The argument list from position <paramref name="from"/> on as one <c>T[]</c> expression when a
    /// table(ALL) argument is among them (else null, and the caller keeps its comma-list form):
    /// runs of written operands become array literals, each ALL an <see cref="AllArgsExpr"/>, joined
    /// in source order by <c>IntrinsicArguments.ArgConcat</c>, the one array a <c>params ReadOnlySpan&lt;T&gt;</c> body takes.</summary>
    /// <param name="ic">The function reference.</param>
    /// <param name="from">The 0-based index of the first argument the list takes.</param>
    /// <param name="csType">The type of one array element.</param>
    /// <param name="render">Renders one operand as <paramref name="csType"/>.</param>
    /// <param name="lead">When given, renders the list's first argument (the operand at <paramref name="from"/>, or
    /// the first element that operand's table(ALL) enumerates), a leading argument with its own intake.</param>
    internal EmitExpr? ArgArray(BoundIntrinsicCall ic, int from, EmitType csType, Func<BoundOperand, EmitExpr> render,
        Func<BoundOperand, EmitExpr>? lead = null)
    {
        if (!ic.Args.Skip(from).Any(a => a is BoundFieldOperand { Place: TableAllPlace })) return null;
        var arrayType = new ArrayType(csType);
        var parts = new List<EmitExpr>();
        var run = new List<EmitExpr>();
        void Flush() { if (run.Count > 0) { parts.Add(ArrayOfItems(csType, run.Select(item => Returned(B, item, csType)))); run.Clear(); } }
        Func<BoundOperand, EmitExpr>? firstLead = lead;   // consumed by the first argument only
        foreach (var a in ic.Args.Skip(from))
        {
            if (a is BoundFieldOperand { Place: TableAllPlace all }) { Flush(); parts.Add(AllArgsExpr(all, csType, render, firstLead)); }
            else run.Add((firstLead ?? render)(a));
            firstLead = null;
        }
        Flush();
        return parts.Count == 1 ? parts[0]
            : B.Call(new MethodInstance(RuntimeRefs.IntrinsicArguments.ArgConcat, [csType]), null, B.ArrayInit(arrayType, [.. parts]));
    }

    /// <summary>A body with a leading positional argument and a <c>params</c> tail (PRESENT-VALUE's rate, then the
    /// amounts): the tail may enumerate; a table(ALL) in the leading position itself is legal too (§2023:15.3 puts no
    /// position on the ALL, "as if each table element … were specified"), so then the flat list is bound once
    /// and split at run time.</summary>
    /// <param name="ic">The function reference, whose first argument is the leading one.</param>
    /// <param name="method">The runtime body.</param>
    /// <param name="prefix">The arguments written before the leading one, a mode or a setting; empty for none.</param>
    /// <param name="csType">The type of the leading argument and of one element of the tail.</param>
    /// <param name="render">Renders one operand as <paramref name="csType"/>.</param>
    /// <param name="mid">The arguments between the leading one and the tail, null for none.</param>
    /// <param name="lead">The leading argument's own intake (PRESENT-VALUE's screened discount base), in place of
    /// <paramref name="render"/>. Also when that argument is itself a table(ALL): the lead then
    /// renders the enumeration's FIRST element, argument-1 (ISO §2023:15.3 AR14's left-to-right order), from the
    /// element operand, inside the walk (<c>IntrinsicArguments.AllArgs</c>'s lead lambda), before it joins the list.
    /// Screening the list's <c>[0]</c> instead would read a binary64 image: a legal rate −0.99999999999999999999 is
    /// already −1.0 there and would be refused under §2023:15.74.3 r2.</param>
    internal EmitExpr LeadThenTail(BoundIntrinsicCall ic, RuntimeBody method, EmitExpr[] prefix, EmitType csType, Func<BoundOperand, EmitExpr> render, EmitExpr[]? mid = null, Func<BoundOperand, EmitExpr>? lead = null)
    {
        if (ic.Args[0] is BoundFieldOperand { Place: TableAllPlace })
        {
            // IntrinsicArguments.With(list, xs => body(prefix…, xs[0], mid…, xs.AsSpan(1))): the list is evaluated once, its first element the leading argument
            var list = ArgArray(ic, 0, csType, render, lead)!;
            var arrayType = new ArrayType(csType);
            // a fresh name for each binding: one may stand in another's list, and a nested binding's parameter must not hide the outer one
            var parameter = B.Stamp(new ParameterDecl(ctx.RequiredTree(nameof(FunctionArgumentLists)).Names.Next(NameStems.TableAllArguments), arrayType, Nullability.Oblivious, null));
            EmitExpr Xs() => B.Load(B.ParamAt(0, parameter.Name, arrayType));
            var rest = B.Call(new MethodInstance(RuntimeRefs.MemoryExtensions.AsSpan_TArray_Int32, [csType]), null, Xs(), Int(1));
            var body = Body(method, [.. prefix, B.Load(B.ElementAt(Xs(), Int(0))), .. mid ?? [], rest]);
            var lambda = B.Lambda(null, [parameter], B.Block(B.Return(body)), new GenericInstance(RuntimeRefs.Types.Func_2, [arrayType, body.Type]), isStatic: false);
            return B.Call(new MethodInstance(RuntimeRefs.IntrinsicArguments.With, [arrayType, body.Type]), null, list, lambda);
        }
        EmitExpr[] tail = ArgArray(ic, 1, csType, render) is { } array ? [array] : [.. ic.Args.Skip(1).Select(render)];
        return Body(method, [.. prefix, (lead ?? render)(ic.Args[0]), .. (mid ?? []), .. tail]);
    }

    /// <summary>A TABLE(ALL) argument list over one element expression (<c>IntrinsicArguments.AllArgs&lt;T&gt;</c>, ISO §2023:15.3 AR13): the ranges of the enumerated levels, outermost
    /// first, each a lambda over the index vector (<c>v =&gt; (long)count</c>, so a nested dynamic-capacity table's capacity reads the outer occurrence's), the element lambda, and an
    /// optional lead lambda for the first. <paramref name="element"/> is <c>T</c>; <paramref name="elementValue"/> and <paramref name="lead"/> build each value over the index vector,
    /// which the place tree reads as the lambda's parameter while it is built (<see cref="PlaceTree.Bind"/>).</summary>
    private static EmitExpr TableAllArgs(EmitBuilder b, PlaceTree places, EmitType element, TableAllPlace all, Func<EmitExpr> elementValue, Func<EmitExpr>? lead)
    {
        var counts = all.Counts.Select(c => (EmitExpr)OverIndices(b, places, all, LongType, () => places.LongOf(places.OccurrenceCount(c)))).ToImmutableArray();
        var range = new GenericInstance(RuntimeRefs.Types.Func_2, [IndexVector, LongType]);
        ImmutableArray<EmitExpr> args = [b.ArrayInit(range, counts), OverIndices(b, places, all, element, elementValue)];
        args = args.Add(lead is null ? b.Constant(new GenericInstance(RuntimeRefs.Types.Func_2, [IndexVector, element]), null) : OverIndices(b, places, all, element, lead));
        return b.Call(new MethodInstance(RuntimeRefs.IntrinsicArguments.AllArgs, [element]), null, args);
    }

    /// <summary><paramref name="value"/> as the <paramref name="result"/> a lambda returns or an argument array holds: C#'s implicit conversion of a native integer to the <c>Int128</c> an exact element is
    /// (<see cref="NumValue.Widened"/>) or of an <c>int</c> to a <c>long</c>; any other pair is a defect of the element's renderer.</summary>
    private static EmitExpr Returned(EmitBuilder b, EmitExpr value, EmitType result) => value.Type == result ? value
        : EmitTypeText.Is(result, Primitive.Int128) && NumValue.Widened(b, value) is { } wide ? wide
        : EmitTypeText.Is(result, Primitive.Int64) && EmitTypeText.Is(value.Type, Primitive.Int32) ? b.Convert(value, result, ConversionKind.NumericWiden, isImplicit: true)
        : throw new InvalidOperationException($"a table(ALL) element of {EmitTypeText.Format(value.Type)} where the enumeration takes {EmitTypeText.Format(result)}");

    private static readonly EmitType LongType = new PrimitiveType(Primitive.Int64);

    private static readonly EmitType IndexVector = new ArrayType(LongType);

    /// <summary>The lambda <c>v =&gt; value</c> of <c>Func&lt;long[], T&gt;</c> over <paramref name="all"/>'s index vector <c>v</c>, its parameter declared to the place tree while
    /// <paramref name="value"/> is built. It is no static lambda: an element of a program's table reads the program's fields.</summary>
    private static Lambda OverIndices(EmitBuilder b, PlaceTree places, TableAllPlace all, EmitType result, Func<EmitExpr> value) =>
        places.OverIndices(all, result, () => Returned(b, value(), result));
}
