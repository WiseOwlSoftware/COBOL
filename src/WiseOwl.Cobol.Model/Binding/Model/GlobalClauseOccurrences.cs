// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE CLAUSE OCCURRENCES OF A PROGRAM THAT A PROGRAM CONTAINED IN IT READS: those of a file it reaches by a global name (the file's own, or
/// one of its records') and those of each occurs-depending table of a global record (§2002:8.4.5.1.1). A contained program's statement
/// identifies the operand (§2002:14.5.4; §2002:13.16.36.3 GR7), and a subscript the procedure phase reads
/// (<see cref="ClauseOccurrence.ReadByProcedurePhase"/>) reads temporaries and storage of the program that writes the clause, so a member of
/// THAT program's class evaluates it and the contained program calls the member (<c>Lowering.Emit.ClauseSubscriptMembers</c>). The binder, which
/// makes each such position a <see cref="PositionEvaluated"/>, and the emitter, which declares its member, both read this one list.
/// </summary>
public static class GlobalClauseOccurrences
{
    /// <summary>The occurrences, of the program that declares <paramref name="files"/> and the records <paramref name="roots"/>.</summary>
    public static IEnumerable<ClauseOccurrence> Of(IEnumerable<FileModel> files, IEnumerable<DataItem> roots)
    {
        var reached = files.Where(f => f.IsGlobal || f.Records.Any(r => r.IsGlobalName)).ToList();
        return reached.SelectMany(f => f.ClauseOccurrences)
            .Concat(roots.Where(r => r.IsGlobalName).Concat(reached.SelectMany(f => f.Records)).SelectMany(RecordTree.SelfAndDescendantsOf)
                .Select(d => d.OccursSpec?.DependingOccurrence).OfType<ClauseOccurrence>())
            .Distinct<ClauseOccurrence>(ReferenceEqualityComparer.Instance);
    }
}
