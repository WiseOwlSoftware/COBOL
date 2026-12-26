// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE COMPILE-TIME HALF OF <see cref="ModuleRepresentation"/> (DESIGN-external-repository §15.4): a unit of the external repository whose module
/// stores the sign of its items by the other <c>--sign-encoding</c> cannot run with a group that holds such items too, so the
/// REPOSITORY entry that names it is refused here (REPO-14) and not first when the run unit registers the module. So is an expansion
/// of a parameterized class another compilation published, which is compiled under the state its definition was published with (§10.5).
/// <para>It asks the group's data descriptions, which are what a source states; the module's own statement is read of its finished tree
/// (<c>ModuleSignEncoding</c>) and counts the profiles its code makes as well. A pair that only the tree shows is refused by the registration.
/// A prototype is no module of the run unit, so its entry's encoding says nothing of the element it describes.</para>
/// </summary>
internal static class RepresentationCheck
{
    public static void Run(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, ExpansionPlacements expansions, SourceMap sources,
        RepositoryIndexCache repository, EditionContext edition)
    {
        var findings = new List<(DiagnosticCursor At, string Text)>();
        foreach (var (origin, at) in repository.Used)
            if (origin.Kind is RepositoryUnitKind.Program or RepositoryUnitKind.Function or RepositoryUnitKind.Class or RepositoryUnitKind.Interface or RepositoryUnitKind.Expansion
                && origin.SignEncoding is { } encoding && ModuleRepresentation.Conflict(encoding, "this compilation", edition.SignEncoding) is { } conflict)
                findings.Add((at, $"{origin.Describe(Word(origin.Kind))} cannot be used: {conflict}"));
        foreach (var cls in classes)
            if (!expansions.EmittedHere(cls.Symbol.ClrName) && sources.ExpansionOf(cls.Symbol) is { } expansion
                && ModuleRepresentation.Conflict(expansion.Skeleton.State.SignEncoding, "this compilation", edition.SignEncoding) is { } conflict && Holds(cls))
                findings.Add((ExpansionToken.CursorOf(expansion.Entry.Start), $"the expansion \"{cls.Symbol.ExternalizedName}\" of the parameterized class {expansion.Skeleton.Name} cannot be used: {conflict}"));
        // No conflict, no walk of the group's data: a compilation against modules of its own encoding pays the comparison alone.
        if (findings.Count == 0 || !(units.Any(u => Holds(u.Data)) || classes.Any(c => expansions.EmittedHere(c.Symbol.ClrName) && Holds(c)))) return;
        foreach (var (at, text) in findings)
        {
            using var _ = edition.At(at);
            edition.Error(DiagnosticCatalog.RepositoryEntryRepresentation, $"{text} (ISO §2023:13.18.52.4 GR4)");
        }
    }

    private static string Word(RepositoryUnitKind kind) => kind switch
    {
        RepositoryUnitKind.Program => "program",
        RepositoryUnitKind.Function => "function",
        RepositoryUnitKind.Interface => "interface",
        _ => "class",
    };

    private static bool Holds(OoClassUnit cls) => Holds(cls.Data) || Holds(cls.FactoryData);

    private static bool Holds(DataBindResult data) =>
        data.Forest.Roots.SelectMany(RecordTree.SelfAndDescendantsOf).Any(static i => i.Pic is { HasOverpunchedSign: true });
}
