// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>Which GLOBAL type declarations the TYPE clauses of contained programs reference, read from the parse tree. §2023:8.4.2.2.1 SR4 asks for "any TYPE clause in the source unit", and a source unit is
/// taken with the source units it contains, whose divisions bind after the declaration's.
/// <para>An outermost program is walked once, whichever of the programs in it asks: every TYPE clause is resolved to the nearest declaration of its type-name on the way in, so a program asks about its own declarations
/// alone and no program is read again for each of its containers.</para></summary>
internal sealed class ContainedTypeClauses
{
    private readonly Dictionary<Core.ProgramUnitContext, HashSet<(Core.DataDivisionContext, CobolName)>> _referenced = new(ReferenceEqualityComparer.Instance);

    /// <summary>Whether a program contained in the one <paramref name="declaring"/> is the data division of references the GLOBAL type declaration <paramref name="typeName"/> it writes there.</summary>
    internal bool Reference(Core.DataDivisionContext declaring, CobolName typeName)
    {
        Core.ProgramUnitContext? outermost = null;
        for (var up = declaring.Parent; up is not null; up = up.Parent) outermost = up as Core.ProgramUnitContext ?? outermost;
        if (outermost is null) return false;
        if (!_referenced.TryGetValue(outermost, out var referenced)) _referenced[outermost] = referenced = Walk(outermost);
        return referenced.Contains((declaring, typeName));
    }

    private static HashSet<(Core.DataDivisionContext, CobolName)> Walk(Core.ProgramUnitContext outermost)
    {
        HashSet<(Core.DataDivisionContext, CobolName)> referenced = [];
        Stack<(Core.NestedProgramContext Program, ImmutableDictionary<CobolName, Core.DataDivisionContext> Visible)> pending = new();
        Read(outermost.dataDivision(), outermost.nestedProgram(), ImmutableDictionary<CobolName, Core.DataDivisionContext>.Empty);
        while (pending.TryPop(out var next)) Read(next.Program.dataDivision(), next.Program.nestedProgram(), next.Visible);
        return referenced;

        void Read(Core.DataDivisionContext? data, Core.NestedProgramContext[] contained, ImmutableDictionary<CobolName, Core.DataDivisionContext> visible)
        {
            // A type-name the program declares names its own declaration there (§2023:8.4.6.2.1 GR3a), and in the programs it contains only when it is GLOBAL.
            var below = visible;
            if (data is not null)
            {
                HashSet<CobolName> own = [];
                List<CobolName> written = [];
                foreach (var entry in ParseTreeWalk.Descendants(data).OfType<Core.DataDescriptionEntryContext>())
                {
                    var clauses = entry.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause() ?? [];
                    foreach (var clause in clauses)
                        if (clause.TypeRefName() is { } type) written.Add(NameKeys.Key(type));
                    if (!clauses.Any(static c => c.typedefClause() is not null) || entry.dataName()?.GetText() is not { } name) continue;
                    own.Add(NameKeys.Key(name));
                    if (clauses.Any(static c => c.globalClause() is not null)) below = below.SetItem(NameKeys.Key(name), data);
                }
                foreach (var type in written)
                    if (!own.Contains(type) && visible.TryGetValue(type, out var declaring)) referenced.Add((declaring, type));
            }
            foreach (var program in contained) pending.Push((program, below));
        }
    }
}
