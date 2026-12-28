// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers;
using System.Collections.Immutable;
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>
/// Builds one method body and finishes it, once, below the writer seam.
/// The lowering emits instructions in their long forms with labels for targets; <see cref="Build"/> then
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
    // The instructions emitted so far, in a buffer from the shared pool that Build returns: a module's bodies would otherwise grow and drop a buffer each.
    private IlInstruction[] _code = ArrayPool<IlInstruction>.Shared.Rent(64);
    private int _count;
    private bool _built;
    private readonly List<int> _labelPositions = [];
    private readonly List<IlLocal> _locals = [];
    private readonly List<IlLocal> _inUse = [];   // the unnamed locals declared since then
    private readonly Dictionary<IlType, Stack<IlLocal>> _spare = [];   // the unnamed locals no value is read from again (ReleaseTemporaries)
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
    public int Count => _count;

    /// <summary>Declare a local in the innermost open scope. A named local is listed in that scope for the debugger.</summary>
    public IlLocal DeclareLocal(IlType type, string? name = null, bool pinned = false)
    {
        bool temporary = name is null && !pinned;
        if (temporary && _spare.TryGetValue(type, out var spare) && spare.TryPop(out var again))
        {
            _inUse.Add(again);
            return again;
        }
        var local = new IlLocal(_locals.Count, type, pinned, name);
        _locals.Add(local);
        if (temporary) _inUse.Add(local);
        if (name is not null) _scopes[_openScopes.Peek()].Locals.Add(local);
        return local;
    }

    /// <summary>No value of an unnamed local declared so far is read again: the next declarations of their types are given those locals. A type initializer runs an initializer per numeric
    /// profile of the program, each through a temporary of its own, and a method holds at most 65,534 locals.</summary>
    public void ReleaseTemporaries()
    {
        // Those of one type were taken in the order they were declared in, so the last goes back first and the first declared is the next one given.
        for (int i = _inUse.Count - 1; i >= 0; i--)
        {
            var local = _inUse[i];
            if (!_spare.TryGetValue(local.Type, out var ofType)) _spare.Add(local.Type, ofType = new Stack<IlLocal>());
            ofType.Push(local);
        }
        _inUse.Clear();
    }

    /// <summary>Open a local scope at the next instruction, inside the innermost open one.</summary>
    public void OpenLocalScope()
    {
        _scopes.Add(new OpenScope(_openScopes.Peek(), _count));
        _openScopes.Push(_scopes.Count - 1);
    }

    /// <summary>Close the innermost open local scope before the next instruction. The root scope closes with the body.</summary>
    public void CloseLocalScope()
    {
        if (_openScopes.Count == 1) throw new IlModelException("the method's root scope closes with the body");
        _scopes[_openScopes.Pop()].End = _count;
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
        _labelPositions[label.Id] = _count;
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
        AddPoint(new IlSequencePoint(_count, document, startLine, startColumn, endLine, endColumn));
    }

    /// <summary>The next instruction begins code with no source text: a hidden sequence point, in <paramref name="document"/>.</summary>
    public void MarkHiddenSequencePoint(IlDocument document) =>
        AddPoint(new IlSequencePoint(_count, document, IlSequencePoint.HiddenLine, 0, IlSequencePoint.HiddenLine, 0));

    /// <summary>The point the next instruction carries, or null when none is marked at it.</summary>
    public IlSequencePoint? PendingPoint => _points.Count > 0 && _points[^1].Instruction == _count ? _points[^1] : null;

    /// <summary>Put back at the next instruction what <see cref="PendingPoint"/> returned for it earlier: <paramref name="point"/>, or no point when that
    /// was null. This discards a point marked since then for text that emitted no instruction.</summary>
    public void RestorePendingPoint(IlSequencePoint? point)
    {
        if (PendingPoint is not null) _points.RemoveAt(_points.Count - 1);
        if (point is { } marked) AddPoint(marked);
    }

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
        if (_count == _code.Length)
        {
            ObjectDisposedException.ThrowIf(_built, this);
            IlInstruction[] larger = ArrayPool<IlInstruction>.Shared.Rent(_count * 2);
            _code.AsSpan(0, _count).CopyTo(larger);
            ArrayPool<IlInstruction>.Shared.Return(_code, clearArray: true);
            _code = larger;
        }
        _code[_count++] = new IlInstruction(op, value, reference);
    }

    /// <summary>Finish the body of a method with <paramref name="signature"/>. A builder builds one body: it takes no instruction after it.</summary>
    public IlBody Build(IlMethodSignature signature)
    {
        if (_openScopes.Count != 1) throw new IlModelException($"{_openScopes.Count - 1} local scope(s) left open");
        ObjectDisposedException.ThrowIf(_built, this);
        int n = _count;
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
        // the body is built from code from here on: the buffer goes back to the pool, and the builder builds one body (a later Add or Build throws)
        ArrayPool<IlInstruction>.Shared.Return(_code, clearArray: true);
        _code = [];
        _count = 0;
        _built = true;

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
        int maxStack = MaxStackOf(code, regions, signature, _locals);

        // 5. Sequence points and scopes.
        foreach (IlSequencePoint point in _points)
            if (point.Instruction >= n) throw new IlModelException("a sequence point after the last instruction");
        // A scope is written when it holds an instruction and names a local, as Roslyn writes a block's scope only when the block declares one: a scope
        // that names none is no row, and what it encloses is nested in its nearest written encloser. The root is written whenever any scope is, so every written scope
        // has a written encloser. A scope that holds no instruction (a block that declares a local and prints no code) is written nowhere: its locals are live at no
        // instruction, so no debugger stop can show them.
        var kept = new bool[_scopes.Count];
        for (int i = 1; i < _scopes.Count; i++)
            kept[i] = _scopes[i].Start < _scopes[i].End && _scopes[i].Locals.Count > 0;
        kept[0] = _scopes[0].Locals.Count > 0 || kept.Any(k => k);
        var scopeOrder = Enumerable.Range(0, _scopes.Count).Where(i => kept[i]).ToArray();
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
            int parent = scope.Parent;
            while (parent >= 0 && !newIndex.ContainsKey(parent)) parent = _scopes[parent].Parent;
            scopes.Add(new IlLocalScope(scope.Start, scope.End, parent < 0 ? -1 : newIndex[parent], [.. scope.Locals]));
        }

        // code and offsets are this call's own arrays, handed over without a copy
        return new IlBody(ImmutableCollectionsMarshal.AsImmutableArray(code), ImmutableCollectionsMarshal.AsImmutableArray(offsets), maxStack, [.. _locals], orderedRegions.MoveToImmutable(), [.. _points], scopes.MoveToImmutable());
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

    /// <summary>The greatest evaluation-stack depth, by a walk of control flow that checks the body as it goes: every path's depth, and the verification type of every slot
    /// (<see cref="IlStackTypes"/>: an ill-typed operand or join is an <see cref="IlStackTypeException"/>, the back end's CIL0002).</summary>
    private static int MaxStackOf(IlInstruction[] code, List<IlExceptionRegion> regions, IlMethodSignature signature, IReadOnlyList<IlLocal> locals)
    {
        int n = code.Length, max = 0;
        // Only a branch, leave or switch target and the first instruction of a handler or filter can be entered by more than one path; every other instruction is
        // entered once, by falling through from the one before it or by the scan of code no path reaches (which enters the first unwalked instruction, whose
        // predecessor, walked already, does not fall into it). Only a join therefore keeps the typed stack it was first entered with, to compare a later entry
        // against: stateDepth[i] slots of states from stateStart[i], one buffer for the body.
        var joins = new bool[n];
        foreach (IlInstruction ins in code)
            switch (IlOpInfo.Of(ins.Op).Flow)
            {
                case IlFlow.Branch or IlFlow.ConditionalBranch or IlFlow.Leave: joins[(int)ins.Value] = true; break;
                case IlFlow.Switch: foreach (int target in (ImmutableArray<int>)ins.Reference!) joins[target] = true; break;
            }
        foreach (IlExceptionRegion region in regions)
        {
            joins[region.HandlerStart] = true;
            if (region.Kind == IlRegionKind.Filter) joins[region.FilterStart] = true;
        }
        var walked = new bool[n];
        var stateStart = new int[n];
        var stateDepth = new int[n];
        var states = new List<StackSlot>();
        var work = new Stack<(int Instruction, StackSlot[] Stack)>();
        ImmutableArray<StackSlot> arguments = IlStackTypes.Arguments(signature, null);
        StackSlot returns = signature.ReturnsValue ? IlStackTypes.Of(signature.ReturnType) : StackSlot.Unknown;
        // Pushed in reverse so the entry is walked first; a handler is entered with the exception on the stack
        // (catch and filter) or with it empty (finally).
        for (int r = regions.Count - 1; r >= 0; r--)
        {
            IlExceptionRegion region = regions[r];
            work.Push((region.HandlerStart, region.Kind is IlRegionKind.Catch or IlRegionKind.Filter ? [StackSlot.ObjectRef] : []));
            if (region.Kind == IlRegionKind.Filter) work.Push((region.FilterStart, [StackSlot.ObjectRef]));
        }
        work.Push((0, []));
        int scan = 0;
        var stack = new List<StackSlot>();
        while (true)
        {
            if (work.Count == 0)
            {
                // ECMA-335 III.1.7.5: code no walked path reaches is entered with an empty stack.
                while (scan < n && walked[scan]) scan++;
                if (scan == n) break;
                work.Push((scan, []));
            }
            (int i, StackSlot[] entry) = work.Pop();
            stack.Clear();
            stack.AddRange(entry);
            while (true)
            {
                if (i >= n) throw new IlModelException("control falls off the end of the method body");
                if (walked[i])
                {
                    if (!joins[i]) throw new IlModelException($"instruction {i} ({code[i].Op}) is entered twice and is no branch target or handler start");
                    int seen = stateStart[i];
                    if (stateDepth[i] != stack.Count)
                        throw new IlModelException($"instruction {i} ({code[i].Op}) is reached with stack depths {stateDepth[i]} and {stack.Count}");
                    for (int k = 0; k < stack.Count; k++)
                        if (!IlStackTypes.Merges(states[seen + k], stack[k]))
                            throw new IlStackTypeException($"instruction {i} ({code[i].Op}) is reached with {states[seen + k]} and {stack[k]} in stack slot {k} (ECMA-335 III.1.7.5)");
                    break;
                }
                walked[i] = true;
                if (joins[i])
                {
                    stateStart[i] = states.Count;
                    stateDepth[i] = stack.Count;
                    states.AddRange(stack);
                }
                IlInstruction ins = code[i];
                IlOpInfo info = IlOpInfo.Of(ins.Op);
                int before = stack.Count;
                if (info.Pops != IlOpInfo.Variable && before < info.Pops)
                    throw new IlModelException($"instruction {i} ({ins.Op}) pops {info.Pops} with stack depth {before}");
                Step(ins, i, stack, arguments, locals, signature, returns);
                if (info.Pops != IlOpInfo.Variable && stack.Count != before - info.Pops + info.Pushes)
                    throw new IlModelException($"the stack-type rule of {ins.Op} disagrees with its stack behaviour");
                if (stack.Count > max) max = stack.Count;
                switch (info.Flow)
                {
                    case IlFlow.Next or IlFlow.Prefix:
                        i++;
                        continue;
                    case IlFlow.ConditionalBranch:
                        work.Push(((int)ins.Value, [.. stack]));
                        i++;
                        continue;
                    case IlFlow.Switch:
                        foreach (int target in (ImmutableArray<int>)ins.Reference!) work.Push((target, [.. stack]));
                        i++;
                        continue;
                    case IlFlow.Branch:
                        i = (int)ins.Value;
                        continue;
                    case IlFlow.Leave:
                        i = (int)ins.Value;
                        stack.Clear();
                        continue;
                }
                break;   // IlFlow.Exit
            }
        }
        return max;
    }

    /// <summary>One instruction's effect on the typed stack (<see cref="IlStackTypes"/>; ECMA-335 III.1.5 and each instruction's own clause in Partition III).</summary>
    private static void Step(IlInstruction ins, int i, List<StackSlot> stack, ImmutableArray<StackSlot> arguments, IReadOnlyList<IlLocal> locals,
        IlMethodSignature signature, StackSlot returns)
    {
        StackSlot Pop()
        {
            if (stack.Count == 0) throw new IlModelException($"instruction {i} ({ins.Op}) pops an empty stack");
            StackSlot top = stack[^1];
            stack.RemoveAt(stack.Count - 1);
            return top;
        }
        void Push(StackSlot slot) => stack.Add(slot);
        IlStackTypeException Bad(string what) => new($"instruction {i} ({ins.Op}): {what}");
        // A store pops its value and checks it against the location's type. The location is spelled only when the check fails: a store that
        // names a parameter, local or field would otherwise format its message for every such instruction of every body.
        bool Fits(StackSlot target, out StackSlot value)
        {
            value = Pop();
            return IlStackTypes.Assignable(value, target);
        }
        IlStackTypeException Unassignable(StackSlot value, string where, StackSlot target) => Bad($"stores {value} to {where} of {target} (ECMA-335 III.1.8.1.2.3)");
        void Store(StackSlot target, string where)
        {
            if (!Fits(target, out StackSlot value)) throw Unassignable(value, where, target);
        }
        void Expect(Func<StackSlot, bool> rule, string what)
        {
            StackSlot value = Pop();
            if (!rule(value)) throw Bad($"takes {value} where {what} is required");
        }
        StackSlot Local(long index) => IlStackTypes.Of(locals[(int)index].Type);
        StackSlot Argument(long index) => (int)index < arguments.Length ? arguments[(int)index] : throw new IlModelException($"instruction {i} ({ins.Op}) names argument {index}");
        IlType Operand() => ins.Reference as IlType ?? throw new IlModelException($"instruction {i} ({ins.Op}) carries no type");
        IlType FieldType() => ((IlField)ins.Reference!).FieldType;
        void StoreField()
        {
            StackSlot field = IlStackTypes.Of(FieldType());
            if (!Fits(field, out StackSlot value)) throw Unassignable(value, $"the field {ins.Reference}", field);
        }
        void Binary(bool pointers, bool integersOnly)
        {
            StackSlot b = Pop(), a = Pop();
            StackSlot? result = IlStackTypes.Binary(a, b, pointers);
            if (result is null || (integersOnly && result.Value.Kind == StackKind.Float)) throw Bad($"combines {a} and {b} (ECMA-335 III.1.5 Table {(integersOnly ? 5 : 2)})");
            Push(result.Value);
        }
        void Compare(bool equality)
        {
            StackSlot b = Pop(), a = Pop();
            if (!IlStackTypes.Comparable(a, b, equality)) throw Bad($"compares {a} with {b} (ECMA-335 III.1.5 Table 4)");
        }
        void Convert(StackSlot to)
        {
            Expect(IlStackTypes.Numeric, "a number");
            Push(to);
        }
        static bool Address(StackSlot s) => s.Kind is StackKind.Unknown or StackKind.ManagedPointer or StackKind.NativeInt;
        static bool Reference(StackSlot s) => s.Kind is StackKind.Unknown or StackKind.ObjectRef;
        void LoadIndirect(StackSlot result)
        {
            Expect(Address, "an address");
            Push(result);
        }
        void StoreIndirect(StackSlot value)
        {
            Store(value, "a location");
            Expect(Address, "an address");
        }
        void LoadElement(StackSlot result)
        {
            Expect(IlStackTypes.Integer, "an index");
            Expect(Reference, "an array");
            Push(result);
        }
        void StoreElement(StackSlot value)
        {
            Store(value, "an element");
            Expect(IlStackTypes.Integer, "an index");
            Expect(Reference, "an array");
        }
        void Invoke(bool construct)
        {
            var callee = (IlMethod)ins.Reference!;
            IlMethodSignature called = callee.Signature;
            for (int k = called.Parameters.Length - 1; k >= 0; k--)
            {
                StackSlot parameter = IlStackTypes.Of(called.Parameters[k]);
                if (!Fits(parameter, out StackSlot value)) throw Unassignable(value, $"parameter {k} of {callee}", parameter);
            }
            if (called.HasThis && !construct) Pop();   // the receiver: an object reference, or a managed pointer to a value type
            if (construct)
                Push(callee switch
                {
                    IlMethodRef r => IlStackTypes.Of(r.DeclaringType),
                    IlMethodDef d => IlStackTypes.Of(d.DeclaringType),
                    _ => StackSlot.Unknown,
                });
            else if (called.ReturnsValue) Push(IlStackTypes.Of(called.ReturnType));
        }

        switch (ins.Op)
        {
            case IlOp.Nop or IlOp.Break or IlOp.Volatile or IlOp.Readonly or IlOp.Constrained or IlOp.Br or IlOp.Br_S or IlOp.Leave or IlOp.Leave_S
                or IlOp.Endfinally or IlOp.Rethrow:
                break;
            case IlOp.Ldarg_0 or IlOp.Ldarg_1 or IlOp.Ldarg_2 or IlOp.Ldarg_3 or IlOp.Ldarg_S or IlOp.Ldarg: Push(Argument(ins.Value)); break;
            case IlOp.Ldarga_S or IlOp.Ldarga or IlOp.Ldloca_S or IlOp.Ldloca or IlOp.Ldflda or IlOp.Ldsflda:
                if (ins.Op == IlOp.Ldflda) Pop();
                Push(StackSlot.ManagedPointer);
                break;
            case IlOp.Starg_S or IlOp.Starg:
                StackSlot argument = Argument(ins.Value);
                if (!Fits(argument, out StackSlot argumentValue)) throw Unassignable(argumentValue, $"argument {ins.Value}", argument);
                break;
            case IlOp.Ldloc_0 or IlOp.Ldloc_1 or IlOp.Ldloc_2 or IlOp.Ldloc_3 or IlOp.Ldloc_S or IlOp.Ldloc: Push(Local(ins.Value)); break;
            case IlOp.Stloc_0 or IlOp.Stloc_1 or IlOp.Stloc_2 or IlOp.Stloc_3 or IlOp.Stloc_S or IlOp.Stloc:
                StackSlot local = Local(ins.Value);
                if (!Fits(local, out StackSlot localValue)) throw Unassignable(localValue, $"local {ins.Value}", local);
                break;
            case IlOp.Ldnull or IlOp.Ldstr: Push(StackSlot.ObjectRef); break;
            case >= IlOp.Ldc_I4_M1 and <= IlOp.Ldc_I4: Push(StackSlot.Int32); break;
            case IlOp.Ldc_I8: Push(StackSlot.Int64); break;
            case IlOp.Ldc_R4 or IlOp.Ldc_R8: Push(StackSlot.Float); break;
            case IlOp.Dup:
                StackSlot top = Pop();
                Push(top);
                Push(top);
                break;
            case IlOp.Pop: Pop(); break;
            case IlOp.Call or IlOp.Callvirt: Invoke(construct: false); break;
            case IlOp.Newobj: Invoke(construct: true); break;
            case IlOp.Ret:
                if (signature.ReturnsValue)
                {
                    if (stack.Count == 0) throw new IlModelException($"ret at instruction {i} with stack depth 0; the method returns a value");
                    Store(returns, "the return value");
                }
                if (stack.Count != 0)
                    throw new IlModelException($"ret at instruction {i} with stack depth {stack.Count + (signature.ReturnsValue ? 1 : 0)}; the method returns {(signature.ReturnsValue ? "a value" : "nothing")}");
                break;
            case IlOp.Brfalse or IlOp.Brfalse_S or IlOp.Brtrue or IlOp.Brtrue_S: Expect(IlStackTypes.Testable, "an integer, a reference or a pointer"); break;
            case IlOp.Beq or IlOp.Beq_S or IlOp.Bne_Un or IlOp.Bne_Un_S: Compare(equality: true); break;
            case (>= IlOp.Bge_S and <= IlOp.Blt_S) or (>= IlOp.Bge_Un_S and <= IlOp.Blt_Un_S) or (>= IlOp.Bge and <= IlOp.Blt) or (>= IlOp.Bge_Un and <= IlOp.Blt_Un):
                Compare(equality: false);
                break;
            case IlOp.Switch: Expect(IlStackTypes.Integer, "an integer"); break;
            case IlOp.Ldind_I1 or IlOp.Ldind_U1 or IlOp.Ldind_I2 or IlOp.Ldind_U2 or IlOp.Ldind_I4 or IlOp.Ldind_U4: LoadIndirect(StackSlot.Int32); break;
            case IlOp.Ldind_I8: LoadIndirect(StackSlot.Int64); break;
            case IlOp.Ldind_I: LoadIndirect(StackSlot.NativeInt); break;
            case IlOp.Ldind_R4 or IlOp.Ldind_R8: LoadIndirect(StackSlot.Float); break;
            case IlOp.Ldind_Ref: LoadIndirect(StackSlot.ObjectRef); break;
            case IlOp.Stind_I1 or IlOp.Stind_I2 or IlOp.Stind_I4: StoreIndirect(StackSlot.Int32); break;
            case IlOp.Stind_I8: StoreIndirect(StackSlot.Int64); break;
            case IlOp.Stind_I: StoreIndirect(StackSlot.NativeInt); break;
            case IlOp.Stind_R4 or IlOp.Stind_R8: StoreIndirect(StackSlot.Float); break;
            case IlOp.Stind_Ref: StoreIndirect(StackSlot.ObjectRef); break;
            case IlOp.Add or IlOp.Sub: Binary(pointers: true, integersOnly: false); break;
            case IlOp.Mul or IlOp.Div or IlOp.Rem: Binary(pointers: false, integersOnly: false); break;
            case IlOp.Div_Un or IlOp.Rem_Un or IlOp.And or IlOp.Or or IlOp.Xor or IlOp.Add_Ovf or IlOp.Add_Ovf_Un or IlOp.Mul_Ovf or IlOp.Mul_Ovf_Un
                or IlOp.Sub_Ovf or IlOp.Sub_Ovf_Un:
                Binary(pointers: ins.Op is IlOp.Add_Ovf_Un or IlOp.Sub_Ovf_Un, integersOnly: true);
                break;
            case IlOp.Shl or IlOp.Shr or IlOp.Shr_Un:
                Expect(IlStackTypes.Integer, "a shift amount");
                StackSlot shifted = Pop();
                if (shifted.Kind is not (StackKind.Unknown or StackKind.Int32 or StackKind.Int64 or StackKind.NativeInt or StackKind.ValueType))
                    throw Bad($"shifts {shifted} (ECMA-335 III.1.5 Table 6)");
                Push(shifted);
                break;
            case IlOp.Neg:
                StackSlot negated = Pop();
                if (!IlStackTypes.Numeric(negated) || negated.Kind == StackKind.ManagedPointer) throw Bad($"negates {negated} (ECMA-335 III.1.5 Table 3)");
                Push(negated);
                break;
            case IlOp.Not:
                StackSlot inverted = Pop();
                if (!IlStackTypes.Integer(inverted) && inverted.Kind != StackKind.Int64) throw Bad($"inverts {inverted} (ECMA-335 III.1.5 Table 5)");
                Push(inverted);
                break;
            case IlOp.Conv_I1 or IlOp.Conv_I2 or IlOp.Conv_I4 or IlOp.Conv_U1 or IlOp.Conv_U2 or IlOp.Conv_U4 or IlOp.Conv_Ovf_I1 or IlOp.Conv_Ovf_U1 or IlOp.Conv_Ovf_I2
                or IlOp.Conv_Ovf_U2 or IlOp.Conv_Ovf_I4 or IlOp.Conv_Ovf_U4 or IlOp.Conv_Ovf_I1_Un or IlOp.Conv_Ovf_I2_Un or IlOp.Conv_Ovf_I4_Un or IlOp.Conv_Ovf_U1_Un
                or IlOp.Conv_Ovf_U2_Un or IlOp.Conv_Ovf_U4_Un:
                Convert(StackSlot.Int32);
                break;
            case IlOp.Conv_I8 or IlOp.Conv_U8 or IlOp.Conv_Ovf_I8 or IlOp.Conv_Ovf_U8 or IlOp.Conv_Ovf_I8_Un or IlOp.Conv_Ovf_U8_Un: Convert(StackSlot.Int64); break;
            case IlOp.Conv_I or IlOp.Conv_U or IlOp.Conv_Ovf_I or IlOp.Conv_Ovf_U or IlOp.Conv_Ovf_I_Un or IlOp.Conv_Ovf_U_Un: Convert(StackSlot.NativeInt); break;
            case IlOp.Conv_R4 or IlOp.Conv_R8 or IlOp.Conv_R_Un: Convert(StackSlot.Float); break;
            case IlOp.Ckfinite:
                Expect(s => s.Kind is StackKind.Unknown or StackKind.Float, "a float");
                Push(StackSlot.Float);
                break;
            case IlOp.Ldobj: LoadIndirect(IlStackTypes.Of(Operand())); break;
            case IlOp.Stobj: StoreIndirect(IlStackTypes.Of(Operand())); break;
            case IlOp.Castclass or IlOp.Isinst:
                Expect(Reference, "an object reference");
                Push(StackSlot.ObjectRef);
                break;
            case IlOp.Box:
                // the value must be the operand type's; a reference or by-ref operand is no value type to box (a no-op for a reference, a writer refusal for a by-ref)
                if (Operand().IsValueType) Store(IlStackTypes.Of(Operand()), "a box");
                else Pop();
                Push(StackSlot.ObjectRef);
                break;
            case IlOp.Unbox:
                Expect(Reference, "an object reference");
                Push(StackSlot.ManagedPointer);
                break;
            case IlOp.Unbox_Any:
                Expect(Reference, "an object reference");
                Push(IlStackTypes.Of(Operand()));
                break;
            case IlOp.Throw: Expect(Reference, "an exception object"); break;
            case IlOp.Ldfld:
                Pop();
                Push(IlStackTypes.Of(FieldType()));
                break;
            case IlOp.Stfld:
                StoreField();
                Pop();
                break;
            case IlOp.Ldsfld: Push(IlStackTypes.Of(FieldType())); break;
            case IlOp.Stsfld: StoreField(); break;
            case IlOp.Newarr:
                Expect(IlStackTypes.Integer, "a length");
                Push(StackSlot.ObjectRef);
                break;
            case IlOp.Ldlen:
                Expect(Reference, "an array");
                Push(StackSlot.NativeInt);
                break;
            case IlOp.Ldelema: LoadElement(StackSlot.ManagedPointer); break;
            case IlOp.Ldelem_I1 or IlOp.Ldelem_U1 or IlOp.Ldelem_I2 or IlOp.Ldelem_U2 or IlOp.Ldelem_I4 or IlOp.Ldelem_U4: LoadElement(StackSlot.Int32); break;
            case IlOp.Ldelem_I8: LoadElement(StackSlot.Int64); break;
            case IlOp.Ldelem_I: LoadElement(StackSlot.NativeInt); break;
            case IlOp.Ldelem_R4 or IlOp.Ldelem_R8: LoadElement(StackSlot.Float); break;
            case IlOp.Ldelem_Ref: LoadElement(StackSlot.ObjectRef); break;
            case IlOp.Ldelem: LoadElement(IlStackTypes.Of(Operand())); break;
            case IlOp.Stelem_I: StoreElement(StackSlot.NativeInt); break;
            case IlOp.Stelem_I1 or IlOp.Stelem_I2 or IlOp.Stelem_I4: StoreElement(StackSlot.Int32); break;
            case IlOp.Stelem_I8: StoreElement(StackSlot.Int64); break;
            case IlOp.Stelem_R4 or IlOp.Stelem_R8: StoreElement(StackSlot.Float); break;
            case IlOp.Stelem_Ref: StoreElement(StackSlot.ObjectRef); break;
            case IlOp.Stelem: StoreElement(IlStackTypes.Of(Operand())); break;
            // cgt.un also compares an object reference with null (III.3.25), as the equality comparisons do
            case IlOp.Ceq or IlOp.Cgt_Un:
                Compare(equality: true);
                Push(StackSlot.Int32);
                break;
            case IlOp.Cgt or IlOp.Clt or IlOp.Clt_Un:
                Compare(equality: false);
                Push(StackSlot.Int32);
                break;
            case IlOp.Ldftn: Push(StackSlot.NativeInt); break;
            case IlOp.Ldvirtftn:
                Expect(Reference, "an object reference");
                Push(StackSlot.NativeInt);
                break;
            case IlOp.Initobj: Expect(Address, "an address"); break;
            case IlOp.Sizeof: Push(StackSlot.Int32); break;
            default:
                // an instruction this model does not type: its counts, its results unknown
                IlOpInfo info = IlOpInfo.Of(ins.Op);
                for (int k = 0; k < info.Pops; k++) Pop();
                for (int k = 0; k < info.Pushes; k++) Push(StackSlot.Unknown);
                break;
        }
    }
}
