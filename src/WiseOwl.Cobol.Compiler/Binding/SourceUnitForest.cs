// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The source units of one compilation group as the bind walks them, with the tables made beside them before any unit binds.
/// </summary>
/// <param name="Units">Every program, function and prototype unit in source order, each followed by the programs it contains.</param>
/// <param name="Classes">The group's classes, then the copy sources (<see cref="OoClassTable.CopySources"/>).</param>
/// <param name="Table">The group's class and interface table.</param>
/// <param name="Elements">The per-source-element working state.</param>
/// <param name="Texts">Every text this compilation screens (<c>GroupBindContext.Texts</c>).</param>
/// <param name="Sources">The parse context each unit was made from.</param>
internal sealed record SourceUnitForest(List<BoundUnit> Units, List<OoClassUnit> Classes, OoClassTable Table, SourceElementScopes Elements,
    IReadOnlyList<ParserRuleContext> Texts, SourceMap Sources)
{
    /// <summary>Flatten the compilation group into the ordered unit lists — top-level program units in source
    /// order, each followed by its contained programs (containers precede containees; load-bearing for GLOBAL
    /// inheritance), plus the group's CLASS-ID units (the Phase-3 OO spine). The pass-1 class symbol table
    /// (deep-dive D1) is built HERE — before ANY unit binds — so a driver's typed object references and INVOKEs
    /// resolve classes defined later in the file. A contained <c>nestedProgram</c> parse context is re-shaped
    /// into a synthetic <c>programUnit</c> context (identical child shape) so the per-unit binders consume one
    /// context type.</summary>
    public static SourceUnitForest Collect(
        Core.CompilationUnitContext tree, EditionContext edition, CompileInputs inputs, IOoImporter importer, bool expansionAssembly)
    {
        var variables = inputs.Variables;
        var all = new List<BoundUnit>();
        var sources = new SourceMap();
        var usedClassNames = new HashSet<string>(StringComparer.Ordinal);
        var classDefs = new List<Core.ClassDefinitionContext>();
        var ifaceDefs = new List<Core.InterfaceDefinitionContext>();

        foreach (var group in tree.compilationGroup())
        {
            PrototypeUnitRules.ScreenOrder(group, edition);   // §2023:10.6.2 SR1
            classDefs.AddRange(group.classDefinition());
            ifaceDefs.AddRange(group.interfaceDefinition());   // §2023:11.6 — collected, NEVER silently dropped (the W2 rule)
            foreach (var pu in group.programUnit())
                CollectProgram(pu, null);
        }
        // §2023:9.3.12 / §2023:9.3.13: a parameterized definition is a SKELETON, never a class; each
        // REPOSITORY EXPANDS phrase creates one, and from here on an expansion is an ordinary definition.
        var expanded = OoExpansion.Expand(tree, classDefs, ifaceDefs, edition, inputs.Words, importer, inputs);
        // The group's per-source-element tier first, so a program-only group has it without the class table.
        var elements = new SourceElementScopes(edition, variables);
        var table = OoClassTableBuilder.Build(expanded, elements, sources, edition, inputs, importer, expansionAssembly);
        // The copy sources follow the group's classes: each binds as a class (data, signatures, bodies), after every class of the group so
        // their uid bands follow, and only the copies of its imported class render it (OoClassTable.CopySources).
        var classes = table.Classes.Concat(table.CopySources).Select(sym => new OoClassUnit { Symbol = sym }).ToList();
        // The texts this compilation screens (GroupBindContext.Texts): the written tree, then each expansion of a skeleton
        // read from the repository whose recorded state binds as this group's at the entry. Under another state the group's screens of the
        // text would not say what the skeleton's own compilation said (an edition gate, a permissive downgrade); such an expansion is
        // never compiled here (its own assembly, an imported one, or COBOL2240: ExpansionPlacementPass), and its own compilation screens it.
        List<ParserRuleContext> texts = [tree, .. expanded.RepositoryTexts()
            .Where(e => e.Origin.Skeleton.State.BindsAs(inputs.At(e.Origin.Entry.Start.Line))).Select(e => e.Text)];
        return new(all, classes, table, elements, texts, sources);

        void CollectProgram(Core.ProgramUnitContext ctx, BoundUnit? parent)
        {
            var unit = ProgramIdParagraphBinder.Bind(ctx, parent, all.Count, usedClassNames, edition, variables);
            sources.Add(unit, ctx);
            all.Add(unit);
            parent?.Children.Add(unit);
            foreach (var nested in ctx.nestedProgram())
                CollectProgram(Reparent(nested), unit);
        }
    }

    /// <summary>Re-shape a <c>nestedProgram</c> context into a synthetic <c>programUnit</c> context by adopting
    /// its children (the two rules have the identical child sequence — the generated <c>dataDivision()</c> /
    /// <c>procedureDivision()</c> accessors scan DIRECT children only, so each unit binds exactly its own
    /// subtree, never a containee's — the IC235A nested-scoping lesson).</summary>
    private static Core.ProgramUnitContext Reparent(Core.NestedProgramContext nested)
    {
        var unit = new Core.ProgramUnitContext(null!, -1);
        for (int i = 0; i < nested.ChildCount; i++)
            switch (nested.GetChild(i))
            {
                case ParserRuleContext rc: unit.AddChild(rc); break;
                case ITerminalNode t: unit.AddChild(t); break;
            }
        return unit;
    }
}
