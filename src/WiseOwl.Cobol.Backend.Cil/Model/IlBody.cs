// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>One instruction. In a finished <see cref="IlBody"/> its form is final: a writer encodes <see cref="Op"/> by
/// its value and the operand in the width that opcode states (<see cref="IlOpInfo.OperandSize"/>).</summary>
/// <param name="Op">The instruction.</param>
/// <param name="Value">The numeric operand, by <see cref="IlOperandKind"/>: a local's slot, an argument's index, an
/// integer, a float's bits, or a branch's target instruction index. 0 when the instruction has none.</param>
/// <param name="Reference">The reference operand, by <see cref="IlOperandKind"/>: a string, an <see cref="IlType"/>, an
/// <see cref="IlMethod"/>, an <see cref="IlField"/>, or a jump table's <c>ImmutableArray&lt;int&gt;</c> of target
/// instruction indexes. Null when the instruction has none.</param>
public readonly record struct IlInstruction(IlOp Op, long Value, object? Reference);

/// <summary>A local variable: one slot. The lowering decides slot reuse before the seam; one declared local is one slot.</summary>
/// <param name="Index">The slot.</param>
/// <param name="Type">Its type.</param>
/// <param name="Pinned">A pinned local.</param>
/// <param name="Name">Its name in the PDB; null for a local a debugger does not show.</param>
public sealed record IlLocal(int Index, IlType Type, bool Pinned, string? Name);

/// <summary>The kinds of exception-handling clause (ECMA-335 II.25.4.6).</summary>
public enum IlRegionKind : byte
{
    /// <summary>A typed catch.</summary>
    Catch,
    /// <summary>A filter and its handler.</summary>
    Filter,
    /// <summary>A finally handler.</summary>
    Finally,
    /// <summary>A fault handler.</summary>
    Fault,
}

/// <summary>One exception-handling clause, its bounds as INSTRUCTION INDEXES with exclusive ends (an end may equal the
/// instruction count); <see cref="IlBody.OffsetOf"/> gives a bound's byte offset. A body lists its clauses in the order
/// the image must hold them (an inner clause before the one that encloses it).</summary>
/// <param name="Kind">The clause kind.</param>
/// <param name="TryStart">The first protected instruction.</param>
/// <param name="TryEnd">One past the last protected instruction.</param>
/// <param name="HandlerStart">The handler's first instruction.</param>
/// <param name="HandlerEnd">One past the handler's last instruction.</param>
/// <param name="FilterStart">For <see cref="IlRegionKind.Filter"/>, the filter's first instruction; else -1.</param>
/// <param name="CatchType">For <see cref="IlRegionKind.Catch"/>, the type caught; else null.</param>
public sealed record IlExceptionRegion(IlRegionKind Kind, int TryStart, int TryEnd, int HandlerStart, int HandlerEnd,
    int FilterStart, IlType? CatchType);

/// <summary>A sequence point: the source text the instruction at <paramref name="Instruction"/> begins, or a HIDDEN point
/// (<paramref name="Document"/> null: code a debugger steps through without stopping). Lines and columns are 1-based,
/// the end column exclusive, as the portable PDB records them.</summary>
/// <param name="Instruction">The instruction's index.</param>
/// <param name="Document">The document. A hidden point names one too: the portable PDB gives a body a document, and
/// a body whose every point is hidden has no other.</param>
/// <param name="StartLine">The first line.</param>
/// <param name="StartColumn">The first column.</param>
/// <param name="EndLine">The last line.</param>
/// <param name="EndColumn">One past the last column.</param>
public readonly record struct IlSequencePoint(int Instruction, IlDocument Document, int StartLine, int StartColumn, int EndLine, int EndColumn)
{
    /// <summary>The line a hidden point records (portable PDB: start and end line 0xFEEFEE, columns 0).</summary>
    public const int HiddenLine = 0xFEEFEE;

    /// <summary>Whether this is a hidden point: code with no source text.</summary>
    public bool IsHidden => StartLine == HiddenLine;
}

/// <summary>A local scope: the instructions over which its named locals are visible. A body lists its scopes in portable
/// PDB order (start ascending, then length descending), so an encloser precedes what it encloses and the list's first
/// entry is the method's root scope.</summary>
/// <param name="Start">The first instruction.</param>
/// <param name="End">One past the last instruction.</param>
/// <param name="Parent">The index, in the body's list, of the scope that encloses it; -1 for the root.</param>
/// <param name="Locals">The named locals it declares, by slot.</param>
public sealed record IlLocalScope(int Start, int End, int Parent, ImmutableArray<IlLocal> Locals);

/// <summary>
/// A FINISHED METHOD BODY (kb/Work PB6834; DESIGN-backend-abstraction section 3.5). Only <see cref="IlBodyBuilder.Build"/>
/// makes one, so every body a writer sees has its instruction forms chosen, its offsets and max stack computed, its
/// clauses and scopes ordered, and has passed the builder's checks.
/// </summary>
public sealed class IlBody
{
    private readonly ImmutableArray<int> _offsets;

    internal IlBody(ImmutableArray<IlInstruction> instructions, ImmutableArray<int> offsets, int maxStack,
        ImmutableArray<IlLocal> locals, ImmutableArray<IlExceptionRegion> regions,
        ImmutableArray<IlSequencePoint> sequencePoints, ImmutableArray<IlLocalScope> scopes)
    {
        Instructions = instructions;
        _offsets = offsets;
        MaxStack = maxStack;
        Locals = locals;
        Regions = regions;
        SequencePoints = sequencePoints;
        Scopes = scopes;
    }

    /// <summary>The instructions, in final form.</summary>
    public ImmutableArray<IlInstruction> Instructions { get; }

    /// <summary>The IL stream's length in bytes.</summary>
    public int CodeSize => _offsets[^1];

    /// <summary>The evaluation stack's greatest depth. A writer states this value. Mono.Cecil computes its own and
    /// miscounts (kb/Work PB6835), so the Cecil writer overwrites the written fat header with this value; the differential
    /// checks that both images state it.</summary>
    public int MaxStack { get; }

    /// <summary>The body's header is TINY (ECMA-335 II.25.4.2: one byte, no flags, a max stack of 8 implied) exactly when
    /// its code is under 64 bytes, its max stack is at most 8, and it has no local and no exception clause; else FAT
    /// (II.25.4.3). The model states the form so no library picks it: the System.Reflection.Metadata writer writes it,
    /// and the Mono.Cecil writer refuses an image whose header Cecil chose otherwise.</summary>
    public bool TinyHeader => CodeSize < 64 && MaxStack <= 8 && Locals.IsEmpty && Regions.IsEmpty;

    /// <summary>Locals are zero-initialized (the <c>init</c> flag): always, as every compiler that emits verifiable code sets it.</summary>
    public bool InitLocals => !Locals.IsEmpty;

    /// <summary>The locals, by slot.</summary>
    public ImmutableArray<IlLocal> Locals { get; }

    /// <summary>The exception-handling clauses, in image order.</summary>
    public ImmutableArray<IlExceptionRegion> Regions { get; }

    /// <summary>The sequence points, by ascending instruction; empty for a body with no debug information.</summary>
    public ImmutableArray<IlSequencePoint> SequencePoints { get; }

    /// <summary>The local scopes, in portable PDB order; empty when the body names no local.</summary>
    public ImmutableArray<IlLocalScope> Scopes { get; }

    /// <summary>The byte offset of the instruction at <paramref name="instruction"/>; <see cref="CodeSize"/> for the
    /// instruction count (an exclusive end).</summary>
    public int OffsetOf(int instruction) => _offsets[instruction];

    /// <summary>The byte offset just past the instruction at <paramref name="instruction"/>: what a branch's displacement is relative to.</summary>
    public int EndOffsetOf(int instruction) => _offsets[instruction + 1];
}

/// <summary>A position in a body under construction: a branch target, a region bound or a scope bound.</summary>
public readonly struct IlLabel
{
    internal IlLabel(IlBodyBuilder owner, int id) { Owner = owner; Id = id; }
    internal IlBodyBuilder? Owner { get; }
    internal int Id { get; }
}
