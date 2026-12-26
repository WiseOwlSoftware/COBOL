// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>One per-activation data-pointer seed (<see cref="ObjectCellEmitter.ActivationPointerSeeds"/>): the member <paramref name="Member"/> an activation starts afresh, the value
/// <paramref name="Fresh"/> it starts from, and the statement <paramref name="End"/> that ends the activation's life of a cell (none for a BASED pointer).</summary>
internal sealed record ActivationPointerSeed(FieldRef Member, EmitExpr Fresh, EmitStmt? End)
{
    /// <summary>The place of the member <paramref name="member"/> of the type being built: a static field, or the instance's.</summary>
    public static EmitPlace At(EmitBuilder b, FieldRef member) => b.FieldAt(member.IsStatic ? null : b.Load(b.ThisAt(member.DeclaringType)), member);

    /// <summary>The place of <see cref="Member"/>.</summary>
    public EmitPlace At(EmitBuilder b) => At(b, Member);

    /// <summary>⛔ THE ONE SAVE AND RESTORE OF PER-ACTIVATION CELLS HELD BY MEMBERS OF A SHARED OBJECT (a method's activation; a clause operand's evaluation,
    /// <c>ClauseSubscriptMembers</c>): on entry each member's value is saved in a local and the member starts afresh, and on exit — a <c>finally</c> of what runs between —
    /// this activation's cell ends and the member is the activator's again.</summary>
    public static (ImmutableArray<EmitStmt> Entry, ImmutableArray<EmitStmt> Exit) Around(EmitBuilder b, IReadOnlyList<ActivationPointerSeed> seeds)
    {
        var entry = ImmutableArray.CreateBuilder<EmitStmt>();
        var exit = ImmutableArray.CreateBuilder<EmitStmt>();
        for (int i = 0; i < seeds.Count; i++)
        {
            var seed = seeds[i];
            var saved = b.NewLocal($"__ptrSv{i}", seed.Member.Type);
            entry.Add(b.Commented(b.LocalDecl(saved, b.Load(seed.At(b))), "the activator's data-pointer storage, restored at the exit (ISO §2023:8.6.4)"));
            entry.Add(b.Commented(b.Do(b.Store(seed.At(b), seed.Fresh)), "per-activation data-pointer storage (ISO §2023:8.6.4)"));
            if (seed.End is { } end) exit.Add(end);
            exit.Add(b.Do(b.Store(seed.At(b), b.Load(b.LocalAt(saved)))));
        }
        return (entry.ToImmutable(), exit.ToImmutable());
    }
}
