// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>
/// BUILDS ONE METHOD BODY AND FINISHES IT, ONCE, BELOW THE WRITER SEAM (kb/Work PB6834; DESIGN-backend-abstraction
/// section 3.5). The lowering emits instructions in their LONG forms with labels for targets; <see cref="Build"/> then
/// <list type="number">
/// <item>chooses every final form: the shortest <c>ldloc</c>/<c>stloc</c>/<c>ldloca</c>/<c>ldarg</c>/<c>starg</c>/<c>ldarga</c>/<c>ldc.i4</c>
/// by operand, and the shortest branch and <c>leave</c> by a grow-only sizing pass that starts every branch short and
/// lengthens the ones whose displacement does not fit a signed byte until none changes (so the result is the least fixed
/// point, and never an over-long short branch);</item>
/// <item>computes each instruction's byte offset and the body's max stack by walking control flow from the entry and
/// from every handler (ECMA-335 III.1.7.4, III.1.7.5), refusing a stack underflow, two paths that meet at different
/// depths, a <c>ret</c> at the wrong depth and control that falls off the end;</item>
/// <item>orders the exception clauses so that a clause precedes every clause whose try block or handler encloses it
/// (ECMA-335 I.12.4.2.5), keeping the declared order of the clauses of one try block;</item>
/// <item>orders the local scopes as the portable PDB requires (start ascending, then length descending).</item>
/// </list>
/// Both libraries' silent failures are therefore unreachable: Mono.Cecil is never asked to write a short branch that
/// does not fit, and System.Reflection.Metadata is never handed unsorted scopes. Anything wrong throws
/// <see cref="IlModelException"/> here, before a writer runs.
/// </summary>
public sealed class IlBodyBuilder
{
    private readonly List<IlInstruction> _code = [];
    private readonly List<int> _labelPositions = [];
    private readonly List<IlLocal> _locals = [];
    private readonly List<(IlRegionKind Kind, IlLabel TryStart, IlLabel TryEnd, IlLabel HandlerStart, IlLabel HandlerEnd, IlLabel? FilterStart, IlType? CatchType)> _regions = [];
    private readonly List<IlSequencePoint> _points = [];
    private readonly List<OpenScope> _scopes = [];
    private readonly Stack<int> _openScopes = new();

    private sealed class OpenScope(int parent, int start)
    {
        public readonly int Parent = parent;
        public readonly int Start = start;
        public int End = -1;
        public readonly List<IlLocal> Locals = [];
    }

    /// <summary>A builder for one body. The method's root scope is open from the start.</summary>
    public IlBodyBuilder()
    {
        _scopes.Add(new OpenScope(-1, 0));
        _openScopes.Push(0);
    }

    /// <summary>The number of instructions emitted so far: the index the next one takes.</summary>
    public int Count => _code.Count;

    /// <summary>Declare a local in the innermost open scope. A named local is listed in that scope for the debugger.</summary>
    public IlLocal DeclareLocal(IlType type, string? name = null, bool pinned = false)
    {
        var local = new IlLocal(_locals.Count, type, pinned, name);
        _locals.Add(local);
        if (name is not null) _scopes[_openScopes.Peek()].Locals.Add(local);
        return local;
    }

    /// <summary>Open a local scope at the next instruction, inside the innermost open one.</summary>
    public void OpenLocalScope()
    {
        _scopes.Add(new OpenScope(_openScopes.Peek(), _code.Count));
        _openScopes.Push(_scopes.Count - 1);
    }

    /// <summary>Close the innermost open local scope before the next instruction. The root scope closes with the body.</summary>
    public void CloseLocalScope()
    {
        if (_openScopes.Count == 1) throw new IlModelException("the method's root scope closes with the body");
        _scopes[_openScopes.Pop()].End = _code.Count;
    }

    /// <summary>A new label, not yet placed.</summary>
    public IlLabel DefineLabel()
    {
        _labelPositions.Add(-1);
        return new IlLabel(this, _labelPositions.Count - 1);
    }

    /// <summary>Place <paramref name="label"/> at the next instruction. A label is placed once.</summary>
    public void MarkLabel(IlLabel label)
    {
        Own(label);
        if (_labelPositions[label.Id] >= 0) throw new IlModelException($"label {label.Id} is placed twice");
        _labelPositions[label.Id] = _code.Count;
    }

    /// <summary>A new label placed at the next instruction.</summary>
    public IlLabel MarkNewLabel()
    {
        IlLabel label = DefineLabel();
        MarkLabel(label);
        return label;
    }

    /// <summary>The next instruction begins the source text given (1-based lines and columns, the end column exclusive).
    /// A second point for one instruction replaces the first: an instruction has one.</summary>
    public void MarkSequencePoint(IlDocument document, int startLine, int startColumn, int endLine, int endColumn)
    {
        if (startLine < 1 || startLine >= IlSequencePoint.HiddenLine || startColumn < 1 || endLine < startLine || (endLine == startLine && endColumn <= startColumn))
            throw new IlModelException($"a sequence point ({startLine},{startColumn})-({endLine},{endColumn}) is not a source span");
        AddPoint(new IlSequencePoint(_code.Count, document, startLine, startColumn, endLine, endColumn));
    }

    /// <summary>The next instruction begins code with no source text: a hidden sequence point, in <paramref name="document"/>.</summary>
    public void MarkHiddenSequencePoint(IlDocument document) =>
        AddPoint(new IlSequencePoint(_code.Count, document, IlSequencePoint.HiddenLine, 0, IlSequencePoint.HiddenLine, 0));

    private void AddPoint(IlSequencePoint point)
    {
        if (_points.Count > 0 && _points[^1].Instruction == point.Instruction) _points[^1] = point;
        else _points.Add(point);
    }

    /// <summary>Emit an instruction with no operand.</summary>
    public void Emit(IlOp op) => Add(op, IlOperandKind.None, 0, null);

    /// <summary>Emit <see cref="IlOp.Ldc_I4"/> (<see cref="Build"/> picks its form) or another 32-bit-integer instruction.</summary>
    public void Emit(IlOp op, int value) => Add(op, IlOperandKind.Int32, value, null);

    /// <summary>Emit <see cref="IlOp.Ldc_I8"/>.</summary>
    public void Emit(IlOp op, long value) => Add(op, IlOperandKind.Int64, value, null);

    /// <summary>Emit <see cref="IlOp.Ldc_R8"/>.</summary>
    public void Emit(IlOp op, double value) => Add(op, IlOperandKind.Float64, BitConverter.DoubleToInt64Bits(value), null);

    /// <summary>Emit <see cref="IlOp.Ldc_R4"/>.</summary>
    public void Emit(IlOp op, float value) => Add(op, IlOperandKind.Float32, BitConverter.SingleToInt32Bits(value), null);

    /// <summary>Emit <see cref="IlOp.Ldstr"/>.</summary>
    public void Emit(IlOp op, string value) => Add(op, IlOperandKind.String, 0, value);

    /// <summary>Emit an instruction that names a type (<see cref="IlOp.Ldtoken"/> included).</summary>
    public void Emit(IlOp op, IlType type) => Add(op, IlOpInfo.Of(op).Operand == IlOperandKind.Token ? IlOperandKind.Token : IlOperandKind.Type, 0, type);

    /// <summary>Emit an instruction that names a method (<see cref="IlOp.Ldtoken"/> included).</summary>
    public void Emit(IlOp op, IlMethod method)
    {
        if (op == IlOp.Newobj && !method.Signature.HasThis) throw new IlModelException($"newobj names {method}, which is not an instance constructor");
        Add(op, IlOpInfo.Of(op).Operand == IlOperandKind.Token ? IlOperandKind.Token : IlOperandKind.Method, 0, method);
    }

    /// <summary>Emit an instruction that names a field (<see cref="IlOp.Ldtoken"/> included).</summary>
    public void Emit(IlOp op, IlField field) => Add(op, IlOpInfo.Of(op).Operand == IlOperandKind.Token ? IlOperandKind.Token : IlOperandKind.Field, 0, field);

    /// <summary>Emit <see cref="IlOp.Ldloc"/>, <see cref="IlOp.Stloc"/> or <see cref="IlOp.Ldloca"/> on a local of this body.</summary>
    public void Emit(IlOp op, IlLocal local)
    {
        if ((uint)local.Index >= (uint)_locals.Count || !ReferenceEquals(_locals[local.Index], local))
            throw new IlModelException($"local {local.Index} is not a local of this body");
        Add(op, IlOperandKind.Local, local.Index, null);
    }

    /// <summary>Emit <see cref="IlOp.Ldarg"/>, <see cref="IlOp.Starg"/> or <see cref="IlOp.Ldarga"/> on the argument at
    /// <paramref name="index"/> (0 is <c>this</c> in an instance method). <see cref="Build"/> checks the index against the signature.</summary>
    public void EmitArgument(IlOp op, int index) => Add(op, IlOperandKind.Argument, index, null);

    /// <summary>Emit a branch or a <c>leave</c> to <paramref name="target"/>, by kind: the long form's name, whose size
    /// <see cref="Build"/> decides.</summary>
    public void Branch(IlOp op, IlLabel target)
    {
        Own(target);
        Add(op, IlOperandKind.Branch, target.Id, null);
    }

    /// <summary>Emit a <c>switch</c> over <paramref name="targets"/>.</summary>
    public void Switch(ImmutableArray<IlLabel> targets)
    {
        if (targets.IsDefaultOrEmpty) throw new IlModelException("a switch with no target");
        var ids = ImmutableArray.CreateBuilder<int>(targets.Length);
        foreach (IlLabel target in targets)
        {
            Own(target);
            ids.Add(target.Id);
        }
        Add(IlOp.Switch, IlOperandKind.Switch, 0, ids.MoveToImmutable());
    }

    /// <summary>Declare a typed catch: [<paramref name="tryStart"/>, <paramref name="tryEnd"/>) is protected by the
    /// handler [<paramref name="handlerStart"/>, <paramref name="handlerEnd"/>), which catches <paramref name="catchType"/>.
    /// The clauses of one try block are declared in the order they are tried.</summary>
    public void AddCatch(IlLabel tryStart, IlLabel tryEnd, IlLabel handlerStart, IlLabel handlerEnd, IlType catchType) =>
        AddRegion(IlRegionKind.Catch, tryStart, tryEnd, handlerStart, handlerEnd, null, catchType);

    /// <summary>Declare a finally handler.</summary>
    public void AddFinally(IlLabel tryStart, IlLabel tryEnd, IlLabel handlerStart, IlLabel handlerEnd) =>
        AddRegion(IlRegionKind.Finally, tryStart, tryEnd, handlerStart, handlerEnd, null, null);

    /// <summary>Declare a fault handler.</summary>
    public void AddFault(IlLabel tryStart, IlLabel tryEnd, IlLabel handlerStart, IlLabel handlerEnd) =>
        AddRegion(IlRegionKind.Fault, tryStart, tryEnd, handlerStart, handlerEnd, null, null);

    /// <summary>Declare a filter: the filter block [<paramref name="filterStart"/>, <paramref name="handlerStart"/>)
    /// decides whether the handler runs.</summary>
    public void AddFilter(IlLabel tryStart, IlLabel tryEnd, IlLabel filterStart, IlLabel handlerStart, IlLabel handlerEnd) =>
        AddRegion(IlRegionKind.Filter, tryStart, tryEnd, handlerStart, handlerEnd, filterStart, null);

    private void AddRegion(IlRegionKind kind, IlLabel tryStart, IlLabel tryEnd, IlLabel handlerStart, IlLabel handlerEnd, IlLabel? filterStart, IlType? catchType)
    {
        Own(tryStart); Own(tryEnd); Own(handlerStart); Own(handlerEnd);
        if (filterStart is { } f) Own(f);
        _regions.Add((kind, tryStart, tryEnd, handlerStart, handlerEnd, filterStart, catchType));
    }

    private void Own(IlLabel label)
    {
        if (!ReferenceEquals(label.Owner, this)) throw new IlModelException("a label of another body");
    }

    private void Add(IlOp op, IlOperandKind given, long value, object? reference)
    {
        IlOpInfo info = IlOpInfo.Of(op);
        if (info.Long != op)
            throw new IlModelException($"{op} is a short form: the lowering emits {info.Long} and the body builder chooses the form");
        if (info.Operand != given)
            throw new IlModelException($"{op} takes a {info.Operand} operand, not a {given}");
        _code.Add(new IlInstruction(op, value, reference));
    }

    /// <summary>Finish the body of a method with <paramref name="signature"/>.</summary>
    public IlBody Build(IlMethodSignature signature)
    {
        if (_openScopes.Count != 1) throw new IlModelException($"{_openScopes.Count - 1} local scope(s) left open");
        int n = _code.Count;
        if (n == 0) throw new IlModelException("a method body with no instruction");
        _scopes[0].End = n;

        int Position(IlLabel label, bool target)
        {
            int position = _labelPositions[label.Id];
            if (position < 0) throw new IlModelException($"label {label.Id} is used and never placed");
            if (target && position >= n) throw new IlModelException($"label {label.Id} is a branch target placed after the last instruction");
            return position;
        }

        // 1. Resolve targets to instruction indexes and choose every form that does not depend on distance.
        var code = new IlInstruction[n];
        int argumentCount = signature.Parameters.Length + (signature.HasThis ? 1 : 0);
        for (int i = 0; i < n; i++)
        {
            IlInstruction ins = _code[i];
            switch (IlOpInfo.Of(ins.Op).Operand)
            {
                case IlOperandKind.Branch:
                    ins = ins with { Value = Position(new IlLabel(this, (int)ins.Value), target: true) };
                    break;
                case IlOperandKind.Switch:
                    var ids = (ImmutableArray<int>)ins.Reference!;
                    var targets = ImmutableArray.CreateBuilder<int>(ids.Length);
                    foreach (int id in ids) targets.Add(Position(new IlLabel(this, id), target: true));
                    ins = ins with { Reference = targets.MoveToImmutable() };
                    break;
                case IlOperandKind.Local:
                    ins = ins with { Op = LocalForm(ins.Op, (int)ins.Value) };
                    break;
                case IlOperandKind.Argument:
                    if ((ulong)ins.Value >= (ulong)argumentCount)
                        throw new IlModelException($"argument {ins.Value} of a method with {argumentCount}");
                    ins = ins with { Op = ArgumentForm(ins.Op, (int)ins.Value) };
                    break;
                case IlOperandKind.Int32 when ins.Op == IlOp.Ldc_I4:
                    ins = ins with { Op = ConstantForm((int)ins.Value) };
                    break;
            }
            code[i] = ins;
        }

        // 2. Branch sizing: every branch starts short and only grows, so the loop ends at the least fixed point.
        var offsets = new int[n + 1];
        var isLong = new bool[n];
        bool changed;
        do
        {
            changed = false;
            int offset = 0;
            for (int i = 0; i < n; i++)
            {
                offsets[i] = offset;
                offset += SizeOf(code[i], isLong[i]);
            }
            offsets[n] = offset;
            for (int i = 0; i < n; i++)
            {
                if (isLong[i] || IlOpInfo.Of(code[i].Op).Operand != IlOperandKind.Branch) continue;
                int displacement = offsets[(int)code[i].Value] - offsets[i + 1];
                if (displacement is < sbyte.MinValue or > sbyte.MaxValue)
                {
                    isLong[i] = true;
                    changed = true;
                }
            }
        }
        while (changed);
        for (int i = 0; i < n; i++)
            if (!isLong[i] && IlOpInfo.Of(code[i].Op).Operand == IlOperandKind.Branch)
                code[i] = code[i] with { Op = ShortBranch(code[i].Op) };

        // 3. Regions, as instruction indexes, checked and ordered.
        var regions = new List<IlExceptionRegion>(_regions.Count);
        foreach (var r in _regions)
        {
            int tryStart = Position(r.TryStart, false), tryEnd = Position(r.TryEnd, false);
            int handlerStart = Position(r.HandlerStart, false), handlerEnd = Position(r.HandlerEnd, false);
            int filterStart = r.FilterStart is { } f ? Position(f, false) : -1;
            if (!(tryStart < tryEnd && tryEnd <= handlerStart && handlerStart < handlerEnd)
                || (r.Kind == IlRegionKind.Filter && !(tryEnd <= filterStart && filterStart < handlerStart)))
                throw new IlModelException($"a {r.Kind} clause's bounds are out of order: try [{tryStart},{tryEnd}) filter {filterStart} handler [{handlerStart},{handlerEnd})");
            if ((r.Kind == IlRegionKind.Catch) != (r.CatchType is not null))
                throw new IlModelException($"a {r.Kind} clause {(r.CatchType is null ? "without" : "with")} a catch type");
            regions.Add(new IlExceptionRegion(r.Kind, tryStart, tryEnd, handlerStart, handlerEnd, filterStart, r.CatchType));
        }
        for (int a = 0; a < regions.Count; a++)
            for (int b = a + 1; b < regions.Count; b++)
                if (regions[a].TryStart == regions[b].TryStart && regions[a].TryEnd == regions[b].TryEnd
                    && regions[a].HandlerStart >= regions[b].HandlerStart)
                    throw new IlModelException("the clauses of one try block are declared in the order their handlers are laid out");
        // A clause nested in another's try block or handler spans fewer instructions than its encloser, and the clauses
        // of one try block span more with each later handler; Array.Sort is unstable, so the declared index breaks ties.
        var order = Enumerable.Range(0, regions.Count).ToArray();
        Array.Sort(order, (x, y) =>
        {
            int cx = regions[x].HandlerEnd - regions[x].TryStart, cy = regions[y].HandlerEnd - regions[y].TryStart;
            return cx != cy ? cx.CompareTo(cy) : x.CompareTo(y);
        });
        var orderedRegions = ImmutableArray.CreateBuilder<IlExceptionRegion>(regions.Count);
        foreach (int index in order) orderedRegions.Add(regions[index]);

        // 4. Max stack.
        int maxStack = MaxStackOf(code, regions, signature);

        // 5. Sequence points and scopes.
        foreach (IlSequencePoint point in _points)
            if (point.Instruction >= n) throw new IlModelException("a sequence point after the last instruction");
        var scopeOrder = Enumerable.Range(0, _scopes.Count).Where(i => HoldsNamedLocal(i)).ToArray();
        Array.Sort(scopeOrder, (x, y) =>
        {
            OpenScope sx = _scopes[x], sy = _scopes[y];
            if (sx.Start != sy.Start) return sx.Start.CompareTo(sy.Start);
            int lx = sx.End - sx.Start, ly = sy.End - sy.Start;
            return lx != ly ? ly.CompareTo(lx) : x.CompareTo(y);   // an encloser is declared before what it encloses
        });
        var newIndex = new Dictionary<int, int>(scopeOrder.Length);
        for (int i = 0; i < scopeOrder.Length; i++) newIndex.Add(scopeOrder[i], i);
        var scopes = ImmutableArray.CreateBuilder<IlLocalScope>(scopeOrder.Length);
        foreach (int index in scopeOrder)
        {
            OpenScope scope = _scopes[index];
            if (scope.Start >= scope.End) throw new IlModelException($"a local scope [{scope.Start},{scope.End}) holds no instruction");
            int parent = scope.Parent;
            while (parent >= 0 && !newIndex.ContainsKey(parent)) parent = _scopes[parent].Parent;
            scopes.Add(new IlLocalScope(scope.Start, scope.End, parent < 0 ? -1 : newIndex[parent], [.. scope.Locals]));
        }

        return new IlBody([.. code], [.. offsets], maxStack, [.. _locals], orderedRegions.MoveToImmutable(), [.. _points], scopes.MoveToImmutable());

        // A scope is written when it or a scope inside it names a local: the PDB holds no empty scope, and the root is
        // kept whenever any scope is, so every written scope has a written encloser.
        bool HoldsNamedLocal(int index)
        {
            if (_scopes[index].Locals.Count > 0) return true;
            for (int i = index + 1; i < _scopes.Count; i++)
                if (_scopes[i].Locals.Count > 0 && Encloses(index, i)) return true;
            return false;
        }

        bool Encloses(int outer, int inner)
        {
            for (int p = _scopes[inner].Parent; p >= 0; p = _scopes[p].Parent)
                if (p == outer) return true;
            return false;
        }
    }

    private static IlOp LocalForm(IlOp op, int index) => (op, index) switch
    {
        (IlOp.Ldloc, <= 3) => IlOp.Ldloc_0 + (ushort)index,
        (IlOp.Stloc, <= 3) => IlOp.Stloc_0 + (ushort)index,
        (IlOp.Ldloc, <= byte.MaxValue) => IlOp.Ldloc_S,
        (IlOp.Stloc, <= byte.MaxValue) => IlOp.Stloc_S,
        (IlOp.Ldloca, <= byte.MaxValue) => IlOp.Ldloca_S,
        (_, > ushort.MaxValue - 1) => throw new IlModelException($"local {index} is beyond the 65,534 a method body can hold"),
        _ => op,
    };

    private static IlOp ArgumentForm(IlOp op, int index) => (op, index) switch
    {
        (IlOp.Ldarg, <= 3) => IlOp.Ldarg_0 + (ushort)index,
        (IlOp.Ldarg, <= byte.MaxValue) => IlOp.Ldarg_S,
        (IlOp.Starg, <= byte.MaxValue) => IlOp.Starg_S,
        (IlOp.Ldarga, <= byte.MaxValue) => IlOp.Ldarga_S,
        _ => op,
    };

    private static IlOp ConstantForm(int value) => value switch
    {
        -1 => IlOp.Ldc_I4_M1,
        >= 0 and <= 8 => IlOp.Ldc_I4_0 + (ushort)value,
        >= sbyte.MinValue and <= sbyte.MaxValue => IlOp.Ldc_I4_S,
        _ => IlOp.Ldc_I4,
    };

    private static IlOp ShortBranch(IlOp longForm) => longForm == IlOp.Leave ? IlOp.Leave_S : (IlOp)((ushort)longForm - (IlOp.Br - IlOp.Br_S));

    private static int SizeOf(IlInstruction ins, bool isLong)
    {
        IlOperandKind kind = IlOpInfo.Of(ins.Op).Operand;
        if (kind == IlOperandKind.Branch) return isLong ? 5 : 2;
        return IlOpInfo.OpcodeSize(ins.Op)
            + IlOpInfo.OperandSize(ins.Op, kind == IlOperandKind.Switch ? ((ImmutableArray<int>)ins.Reference!).Length : 0);
    }

    /// <summary>The greatest evaluation-stack depth, by a walk of control flow that checks the body as it goes.</summary>
    private static int MaxStackOf(IlInstruction[] code, List<IlExceptionRegion> regions, IlMethodSignature signature)
    {
        int n = code.Length, max = 0;
        var depthAt = new int[n];
        Array.Fill(depthAt, -1);
        var work = new Stack<(int Instruction, int Depth)>();
        // Pushed in reverse so the entry is walked first; a handler is entered with the exception on the stack
        // (catch and filter) or with it empty (finally and fault).
        for (int r = regions.Count - 1; r >= 0; r--)
        {
            IlExceptionRegion region = regions[r];
            work.Push((region.HandlerStart, region.Kind is IlRegionKind.Catch or IlRegionKind.Filter ? 1 : 0));
            if (region.Kind == IlRegionKind.Filter) work.Push((region.FilterStart, 1));
        }
        work.Push((0, 0));
        int scan = 0;
        while (true)
        {
            if (work.Count == 0)
            {
                // ECMA-335 III.1.7.5: code no walked path reaches is entered with an empty stack.
                while (scan < n && depthAt[scan] >= 0) scan++;
                if (scan == n) break;
                work.Push((scan, 0));
            }
            (int i, int depth) = work.Pop();
            while (true)
            {
                if (i >= n) throw new IlModelException("control falls off the end of the method body");
                if (depthAt[i] >= 0)
                {
                    if (depthAt[i] != depth)
                        throw new IlModelException($"instruction {i} ({code[i].Op}) is reached with stack depths {depthAt[i]} and {depth}");
                    break;
                }
                depthAt[i] = depth;
                IlInstruction ins = code[i];
                IlOpInfo info = IlOpInfo.Of(ins.Op);
                int pops = info.Pops, pushes = info.Pushes;
                if (info.Pops == IlOpInfo.Variable)
                {
                    if (ins.Op == IlOp.Ret)
                    {
                        pops = signature.ReturnsValue ? 1 : 0;
                        if (depth != pops) throw new IlModelException($"ret at instruction {i} with stack depth {depth}; the method returns {(pops == 1 ? "a value" : "nothing")}");
                    }
                    else
                    {
                        IlMethodSignature callee = ((IlMethod)ins.Reference!).Signature;
                        pops = callee.Parameters.Length + (callee.HasThis && ins.Op != IlOp.Newobj ? 1 : 0);
                        pushes = ins.Op == IlOp.Newobj || callee.ReturnsValue ? 1 : 0;
                    }
                }
                if (depth < pops) throw new IlModelException($"instruction {i} ({ins.Op}) pops {pops} with stack depth {depth}");
                depth = depth - pops + pushes;
                if (depth > max) max = depth;
                switch (info.Flow)
                {
                    case IlFlow.Next or IlFlow.Prefix:
                        i++;
                        continue;
                    case IlFlow.ConditionalBranch:
                        work.Push(((int)ins.Value, depth));
                        i++;
                        continue;
                    case IlFlow.Switch:
                        foreach (int target in (ImmutableArray<int>)ins.Reference!) work.Push((target, depth));
                        i++;
                        continue;
                    case IlFlow.Branch:
                        i = (int)ins.Value;
                        continue;
                    case IlFlow.Leave:
                        i = (int)ins.Value;
                        depth = 0;
                        continue;
                }
                break;   // IlFlow.Exit
            }
        }
        return max;
    }
}
